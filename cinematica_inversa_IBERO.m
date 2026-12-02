function resultados = cinematica_inversa_IBERO(modo)
% Cinemática inversa geométrica y planificación de trayectorias del UR5.
% cinematica_inversa_IBERO() calcula y grafica en MATLAB.
% cinematica_inversa_IBERO('orientaciones') anima las dos orientaciones.
% cinematica_inversa_IBERO('quintico') anima la ruta por tramos quínticos.
% cinematica_inversa_IBERO('parametricas') anima la ruta con curvas en B, R y O.

arguments
    modo (1,1) string {mustBeMember(modo,["calcular","orientaciones","quintico","parametricas"])} = "calcular"
end

%% Parámetros DH y herramienta del UR5
% Cinemática en metros y radianes. RoboDK usa milímetros y grados.
dh.a = [0 -0.425 -0.39225 0 0 0];
dh.d = [0.089159 0 0 0.10915 0.09465 0.0823];
dh.alpha = [pi/2 0 0 pi/2 -pi/2 0];
T6TCP = [0 0 1 0.2786; 0 1 0 0; -1 0 0 0.088; 0 0 0 1];
TbaseSuperficie = [0 -1 0 .550; 1 0 0 .100; 0 0 1 -.0944; 0 0 0 1];

%% Objetivos del programa Maquinado IBERO
T = readtable(fullfile(fileparts(mfilename('fullpath')),'objetivos_IBERO.csv'), ...
    'TextType','string');
p = T{:,2:4}/1000;
qInicial = deg2rad(T{1,5:10}).';

%% Definición de las dos orientaciones
% Ambas poses comparten el punto Aproximacion, a 50 mm de la placa.
R1 = [1 0 0; 0 -1 0; 0 0 -1];
b = deg2rad(20);
R2 = R1*[cos(b) 0 sin(b); 0 1 0; -sin(b) 0 cos(b)];
rotaciones = cat(3,R1,R2);

%% Cinemática inversa geométrica y verificación por cinemática directa
orientaciones = repmat(struct('TbaseTCP',[],'qGeometrico',[]),2,1);
angulos = zeros(2,6);
errores = zeros(2,2);
for i = 1:2
    Td = poseBase(TbaseSuperficie,rotaciones(:,:,i),p(1,:).');
    q = inversaGeometrica(Td,T6TCP,dh,qInicial);
    [ep,er] = errorPose(Td,directa(q,dh,T6TCP));
    orientaciones(i) = struct('TbaseTCP',Td,'qGeometrico',q);
    angulos(i,:) = rad2deg(q).';
    errores(i,:) = [1000*norm(ep),rad2deg(norm(er))];
end
resumen = array2table([(1:2).',angulos,errores],'VariableNames', ...
    {'Orientacion','q1_deg','q2_deg','q3_deg','q4_deg','q5_deg','q6_deg', ...
     'Error_mm','Error_grados'});
disp('R1 y R2 respecto al marco Superficie:');
disp(R1);
disp(R2);
disp(resumen);

%% Planificación de trayectorias deseadas
% Límites de los arcos, según los nombres de la estación.
% Las esquinas, los trazos rectos, las bajadas y las retiradas se conservan.
limitesCurvas = ["B_C03","B_C08"; "B_C10","B_C15"; ...
                 "R_C03","R_C08"; "O_C","O_CF"];
curvas = zeros(size(limitesCurvas));
for i = 1:size(limitesCurvas,1)
    curvas(i,:) = [find(T.Objetivo==limitesCurvas(i,1),1), ...
                   find(T.Objetivo==limitesCurvas(i,2),1)];
end

quintico = planificar(p,"quintico",zeros(0,2));
parametricas = planificar(p,"parametricas",curvas);
quintico = resolverPlan(quintico,R1,TbaseSuperficie,T6TCP,dh,qInicial);
parametricas = resolverPlan(parametricas,R1,TbaseSuperficie,T6TCP,dh,qInicial);
for plan = [quintico,parametricas]
    fprintf('%s: %.2f s, %d muestras, error máximo %.3g mm y %.3g grados.\n', ...
        plan.perfil,plan.t(end),numel(plan.t),plan.maxError);
end
resultados = struct('orientaciones',orientaciones,'resumen',resumen, ...
    'quintico',quintico,'parametricas',parametricas,'objetivos',T);
graficar(quintico,parametricas);

%% Ejecución opcional en RoboDK
if modo == "orientaciones"
    giro = planificarGiro(p(1,:),b);
    giro = resolverPlan(giro,R1,TbaseSuperficie,T6TCP,dh,qInicial);
    reproducir(giro,TbaseSuperficie,T6TCP);
elseif modo == "quintico"
    reproducir(quintico,TbaseSuperficie,T6TCP);
elseif modo == "parametricas"
    reproducir(parametricas,TbaseSuperficie,T6TCP);
end
end

function Td = poseBase(TbaseSuperficie,R,p)
Td = TbaseSuperficie*[R p; 0 0 0 1];
end

%% Cinemática directa para verificar la posición y orientación del TCP
function T = directa(q,dh,T6TCP)
T = eye(4);
for i = 1:6
    c = cos(q(i)); s = sin(q(i));
    ca = cos(dh.alpha(i)); sa = sin(dh.alpha(i));
    a = dh.a(i); d = dh.d(i);
    T = T*[c -s*ca s*sa a*c; s c*ca -c*sa a*s; 0 sa ca d; 0 0 0 1];
end
T = T*T6TCP;
end

%% Cinemática inversa geométrica, con ramas de hombro, muñeca y codo
function q = inversaGeometrica(Td,T6TCP,dh,qRef)
% Quita la transformación completa brida–fresa antes de resolver el UR5.
T06 = Td/T6TCP;
R = T06(1:3,1:3);
p05 = T06(1:3,4) - dh.d(6)*R(:,3);
d1 = dh.d(1); d4 = dh.d(4); d5 = dh.d(5);
a2 = dh.a(2); a3 = dh.a(3);
rho = hypot(p05(1),p05(2));
if rho < d4-1e-10
    error('La proyección del centro de muñeca queda fuera del alcance.');
end
phi = atan2(p05(2),p05(1));
raiz = sqrt(max(0,rho^2-d4^2));
q = [];
mejor = inf;
% Dos hombros, dos muñecas y dos codos: hasta ocho ramas.
for q1 = phi + atan2(d4,[-raiz,raiz])
    c1 = cos(q1); s1 = sin(q1);
    c5 = s1*R(1,3)-c1*R(2,3);
    ang5 = acos(max(-1,min(1,c5)));
    for q5 = [ang5,-ang5]
        s5 = sin(q5);
        if abs(s5) < 1e-8
            continue
        end
        q6 = atan2((c1*R(2,2)-s1*R(1,2))/s5, ...
                  (s1*R(1,1)-c1*R(2,1))/s5);
        q234 = atan2(-R(3,3)/s5,-(c1*R(1,3)+s1*R(2,3))/s5);
        px = c1*p05(1)+s1*p05(2)-d5*sin(q234);
        py = p05(3)-d1+d5*cos(q234);
        c3 = (px^2+py^2-a2^2-a3^2)/(2*a2*a3);
        if abs(c3) > 1+1e-10
            continue
        end
        ang3 = acos(max(-1,min(1,c3)));
        for q3 = [ang3,-ang3]
            q2 = atan2(py,px)-atan2(a3*sin(q3),a2+a3*cos(q3));
            candidato = [q1;q2;q3;q234-q2-q3;q5;q6];
            candidato = cercaDe(candidato,qRef);
            [ep,er] = errorPose(Td,directa(candidato,dh,T6TCP));
            distancia = norm(candidato-qRef);
            if norm(ep) < 1e-7 && norm(er) < 1e-7 && distancia < mejor
                q = candidato;
                mejor = distancia;
            end
        end
    end
end
if isempty(q)
    error('No se encontró una rama geométrica regular que satisfaga la pose.');
end
end

function q = cercaDe(q,qRef)
q = qRef+atan2(sin(q-qRef),cos(q-qRef));
q(q > 2*pi) = q(q > 2*pi)-2*pi;
q(q < -2*pi) = q(q < -2*pi)+2*pi;
end

function [ep,er] = errorPose(Td,T)
ep = Td(1:3,4)-T(1:3,4);
E = Td(1:3,1:3)*T(1:3,1:3).';
v = [E(3,2)-E(2,3); E(1,3)-E(3,1); E(2,1)-E(1,2)]/2;
s = norm(v);
c = max(-1,min(1,(trace(E)-1)/2));
angulo = atan2(s,c);
if s > 1e-7
    er = v*(angulo/s);
elseif c >= 0
    er = v;
else
    [V,D] = eig((E+E.')/2,'vector');
    [~,i] = max(D);
    eje = V(:,i);
    if dot(eje,v)<0
        eje = -eje;
    end
    er = angulo*eje;
end
end

%% Construcción del recorrido y del vector de tiempo
function plan = planificar(p,perfil,curvas)
plan = struct('perfil',perfil,'t',0,'p',p(1,:),'v',0,'angY',0, ...
    'esCurva',false);
i = 1;
while i < size(p,1)
    j = i+1;
    arco = find(curvas(:,1)==i,1);
    if ~isempty(arco)
        j = curvas(arco,2);
    end
    puntos = p(i:j,:);
    L = sum(vecnorm(diff(puntos),2,2));
    if L > 1e-12
        vmax = .060; % m/s de avance para traslados en simulación.
        if all(puntos(:,3)<0)
            vmax = .020;
        elseif min(puntos(:,3))<0
            vmax = .012;
        end
        [t,xyz,v] = Trayectorias_deseadas(puntos,L,vmax,~isempty(arco));
        plan.t = [plan.t;plan.t(end)+t(2:end)]; %#ok<AGROW>
        plan.p = [plan.p;xyz(2:end,:)]; %#ok<AGROW>
        plan.v = [plan.v;v(2:end)]; %#ok<AGROW>
        plan.esCurva = [plan.esCurva;repmat(~isempty(arco),numel(t)-1,1)]; %#ok<AGROW>
    end
    i = j;
end
plan.angY = zeros(size(plan.t));
end

%% Función de trayectorias deseadas
function [t,xyz,v] = Trayectorias_deseadas(puntos,L,vmax,esCurva)
if ~esCurva
    %% MÉTODO 1 - POLINOMIO QUÍNTICO
    % s(0)=0, s(1)=1, con velocidad y aceleración nulas en ambos extremos.
    tf = max(.30,1.875*L/vmax);
    u = linspace(0,1,max(ceil(tf/.075),ceil(L/.002))+1).';
    [s,ds] = polinomioQuintico(u);
    xyz = puntos(1,:)+s*(puntos(end,:)-puntos(1,:));
    v = (L/tf)*ds;
else
    %% MÉTODO 2 - CURVAS PARAMÉTRICAS
    % x(s), y(s), z(s) son funciones cúbicas por partes. Los nodos se
    % parametrizan por distancia acumulada entre objetivos de la placa.
    distancia = [0;cumsum(vecnorm(diff(puntos),2,2))];
    sNodos = distancia/distancia(end);
    curva = pchip(sNodos,puntos.');
    [nodos,coef,~,orden,dim] = unmkpp(curva);
    derivada = mkpp(nodos,coef(:,1:end-1).*(orden-1:-1:1),dim);

    % Entrada y salida con rapidez nula, sin detenerse en cada nodo.
    malla = linspace(0,1,max(ceil(L/.001),150)+1).';
    % Conserva el nodo exacto si coincide con un punto de la malla.
    malla(any(abs(malla-sNodos.')<1e-12,2)) = [];
    s = sort([malla;sNodos]);
    u = acos(1-2*s)/pi;
    xyz = ppval(curva,s).';
    ds = pi*sqrt(s.*(1-s));
    rapidezNormalizada = vecnorm(ppval(derivada,s).',2,2).*ds;
    tf = max(.30,max(rapidezNormalizada)/vmax);
    v = rapidezNormalizada/tf;
end
t = tf*u;
end

function [s,ds] = polinomioQuintico(u)
s = 10*u.^3-15*u.^4+6*u.^5;
ds = 30*u.^2.*(1-u).^2;
end

function plan = planificarGiro(p,b)
u = (0:.025:1).';
s = polinomioQuintico(u);
t = [2*u;2+2*u(2:end)];
plan = struct('perfil',"orientaciones",'t',t, ...
    'p',repmat(p,numel(t),1),'angY',b*[s;1-s(2:end)]);
end

%% Cinemática inversa geométrica en los puntos planificados
function plan = resolverPlan(plan,R1,TbaseSuperficie,T6TCP,dh,qInicial)
n = numel(plan.t);
plan.qG = zeros(n,6);
plan.TbaseTCP = zeros(4,4,n);
plan.maxError = zeros(1,2);
qRef = qInicial;
for i = 1:n
    a = plan.angY(i);
    R = R1*[cos(a) 0 sin(a); 0 1 0; -sin(a) 0 cos(a)];
    Td = poseBase(TbaseSuperficie,R,plan.p(i,:).');
    try
        q = inversaGeometrica(Td,T6TCP,dh,qRef);
    catch fallo
        error('Perfil %s, muestra %d (t=%.3f s): %s', ...
            plan.perfil,i,plan.t(i),fallo.message);
    end
    [ep,er] = errorPose(Td,directa(q,dh,T6TCP));
    plan.maxError = max(plan.maxError,[1000*norm(ep),rad2deg(norm(er))]);
    plan.qG(i,:) = q.';
    plan.TbaseTCP(:,:,i) = Td;
    qRef = q;
end
end

function reproducir(plan,TbaseSuperficie,T6TCP)
RDK = Robolink;
robot = RDK.Item('UR5',2);
herramienta = RDK.Item('Fresa_IBERO',4);
superficie = RDK.Item('Superficie ',3);
if ~superficie.Valid()
    superficie = RDK.Item('Superficie',3);
end
if ~(robot.Valid() && herramienta.Valid() && superficie.Valid())
    error('Abre la estación UR5_Grabado_IBERO.rdk con UR5, Fresa_IBERO y Superficie.');
end
q = plan.qG;
T6real = herramienta.PoseTool();
T6real(1:3,4) = T6real(1:3,4)/1000;
TsuperReal = robot.PoseAbs()\superficie.PoseAbs();
TsuperReal(1:3,4) = TsuperReal(1:3,4)/1000;
[ep,er] = errorPose(TbaseSuperficie,TsuperReal);
[et,rt] = errorPose(T6TCP,T6real);
if max(norm(ep),norm(et))>.0002 || max(norm(er),norm(rt))>1e-3
    error('La referencia o el TCP de la estación abierta difieren de los datos del proyecto.');
end
% Verifica el convenio DH con el modelo de RoboDK antes de la animación.
for i = unique([1,round(size(q,1)/2),size(q,1)])
    Treal = robot.SolveFK(rad2deg(q(i,:)));
    Treal(1:3,4) = Treal(1:3,4)/1000;
    [ep,er] = errorPose(plan.TbaseTCP(:,:,i),Treal*T6real);
    if norm(ep)>.001 || norm(er)>deg2rad(.2)
        error('La pose calculada no coincide con el modelo RoboDK abierto.');
    end
end
RDK.setRunMode(1);
inicio = tic;
for i = 1:size(q,1)
    espera = plan.t(i)-toc(inicio);
    if espera > 0
        pause(espera);
    end
    robot.setJoints(rad2deg(q(i,:)));
end
end

function graficar(quintico,parametricas)
figure('Name','IBERO | Planificación de trayectorias','Color','w', ...
    'Position',[100 100 1140 510]);
tiledlayout(2,2,'Padding','compact');
for perfil = [quintico,parametricas]
    nexttile; hold on;
    p = 1000*perfil.p;
    plot(p(:,1),p(:,2),'--','Color',[.67 .70 .75]);
    p(p(:,3)>=0,:) = NaN;
    plot(p(:,1),p(:,2),'-','LineWidth',1.6,'Color',[.09 .36 .67]);
    if perfil.perfil == "parametricas"
        curva = perfil.esCurva | [perfil.esCurva(2:end);false];
        p(~curva,:) = NaN;
        plot(p(:,1),p(:,2),'-','LineWidth',2,'Color',[.75 .24 .14]);
        legend('Traslados','Corte','Curvas paramétricas','Location','south');
        title('Recorrido con curvas paramétricas');
    else
        legend('Traslados','Corte','Location','south');
        title('Recorrido con polinomio quíntico');
    end
    axis equal; grid on;
    xlim([-100 100]); ylim([-82 38]);
    xlabel('X en placa [mm]'); ylabel('Y en placa [mm]');
end
nexttile([1 2]);
plot(quintico.t,1000*quintico.v,'LineWidth',1.05); hold on;
plot(parametricas.t,1000*parametricas.v,'LineWidth',1.05);
xlabel('Tiempo [s]'); ylabel('Rapidez TCP [mm/s]');
title('Rapidez del TCP'); grid on;
legend('Quíntico por tramos','Recorrido con curvas');
end
