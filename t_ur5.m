%% Planificacion De Trayectorias UR5
clear; clc; close all
fprintf('Programa que ejecuta la planificacion de trayectorias de un robot UR5\n\n')
pause(2)
fprintf('Calculando ... \n')
pause(2)

%% Parametros DH - UR5 
    d = [0.089159, 0, 0, 0.10915, 0.09465, 0.0823];
    a = [0, -0.425, -0.39225, 0, 0, 0];
    alp = [pi/2, 0, 0, pi/2, -pi/2, 0];

%% Mover robot
RDK = Robolink; %Hacemos la conexión Matlab-RoboDK
path = RDK.getParam('PATH_LIBRARY'); %Configuración de librería
RDK.ItemList(); %Para visualizar todos los elementos disponibles en RoboDK
RDK.setRunMode(1); %Simulacion

robot = RDK.Item('UR5 - Maquinado IBERO', RDK.ITEM_TYPE_ROBOT);
if ~robot.Valid() || ~strcmp(robot.Name(),'UR5 - Maquinado IBERO')
    robot = RDK.Item('UR5', RDK.ITEM_TYPE_ROBOT);
end
% En la estación UR5.rdk el nombre del marco termina con un espacio.
nombreRef = 'Superficie ';
ref = RDK.Item(nombreRef, RDK.ITEM_TYPE_FRAME);
tool = RDK.Item('Est. herr: Fresa_IBERO', RDK.ITEM_TYPE_TOOL);
if ~tool.Valid() || ~strcmp(tool.Name(),'Est. herr: Fresa_IBERO')
    tool = RDK.Item('Fresa_IBERO', RDK.ITEM_TYPE_TOOL);
end

assert(robot.Valid() && any(strcmp(robot.Name(),{'UR5 - Maquinado IBERO','UR5'})), ...
    'No se encuentra el UR5 del proyecto en la estación activa. Abre UR5.rdk.');
assert(ref.Valid() && strcmp(ref.Name(),nombreRef), ...
    'No se encuentra el marco "Superficie " (con espacio final). Abre UR5.rdk.');
assert(tool.Valid() && any(strcmp(tool.Name(),{'Est. herr: Fresa_IBERO','Fresa_IBERO'})), ...
    'No se encuentra la herramienta "Fresa_IBERO". Abre UR5.rdk.');

robot.setPoseFrame(ref);
robot.setPoseTool(tool.PoseTool());
fprintf('Robot configurado:\t %s \n', robot.Name()) 

% Leer posiciones articulares actuales
estado_inicial=robot.Joints();
fprintf('Configuracion angular inicial:\n')
disp(estado_inicial')
% Leer posicion cartesiana actual
H_inicial=robot.Pose();
fprintf('Posicion cartesiana inicial:\n')
disp(H_inicial(1:3,4)')

%% Objetivos del proyecto  instrucciones MoveL del RDK)
I = {'I_S','I_C','I_CF','I_F'};
B = [{'B_S','B_C'}, arrayfun(@(k)sprintf('B_C%02d',k),2:15,'UniformOutput',false), {'B_CF','B_F'}];
E = {'E_S','E_C','E_C02','E_C03','E_CF','E_F'};
E2 = {'E2_S','E2_C','E2_CF','E2_F'};
R1 = [{'R_S','R_C'}, arrayfun(@(k)sprintf('R_C%02d',k),2:8,'UniformOutput',false), {'R_CF','R_F'}];
R2 = {'R2_S','R2_C','R2_CF','R2_F'};
O = [{'O_S','O_C'}, arrayfun(@(k)sprintf('O_C%02d',k),2:16,'UniformOutput',false), {'O_CF','O_F'}];
grupos = {I,B,E,E2,R1,R2,O};
nombres = [grupos{:}];

% Posiciones objetos
P = zeros(3,numel(nombres));
% Orientacion de la herramienta respecto a la superficie
R = diag([1,-1,-1]);

for k = 1:numel(nombres)
    item = RDK.Item(nombres{k});
    assert(item.Valid(), ['No existe el objetivo: ' nombres{k}]);
    assert(strcmp(item.Name(),nombres{k}), 'Nombre de objetivo no coincide.');

% Pose absoluta superficie
H_superficie = ref.PoseAbs();
% Pose absoluta objetivo 
H_objetivo = item.PoseAbs();
% Transformacion del objetivo respecto a Superficie
H = H_superficie \ H_objetivo;  
P(:,k) = H(1:3,4)/1000; % mm - m
% Comprobar orientacion de la herramienta
assert(norm(H(1:3,1:3)-R,'fro') < 1e-3, ['Orientacion distinta en ' nombres{k}]);
end

%% Polinomio quintico y curvas parametricas
tramos = {};
metodo = [];
T = [];
offset = 0;

for g = 1:numel(grupos)
    W = P(:,offset+(1:numel(grupos{g})));
    % Desplazamiento entre letras
    if g > 1
        previo = P(:,offset);
        assert(previo(3)>0 && W(3,1)>0, ...
            ['Transicion sin altura positiva: ' grupos{g}{1}]);
        tramos{end+1} = [previo W(:,1)];
        metodo(end+1) = 1;
        T(end+1) = 4;
    end

    % Penetracion de la herramienta
    tramos{end+1} = W(:,1:2);
    metodo(end+1) = 1;
    T(end+1) = 2;
    % Objetivos de corte
    corte = W(:,2:end-1);
    % Comprobar profundidad constante
    assert(max(abs(corte(3,:)-corte(3,1))) < 1e-6, ...
        ['Cambios de profundidad en ' grupos{g}{1}]);

    % Trayectorias parametricas para B, R y O
    if ismember(g,[2 5 7])
        tramos{end+1} = corte;
        metodo(end+1) = 2;
        T(end+1) = 15;
    % Trayectorias quinticas para segmentos rectilineos
    else
        for j = 1:size(corte,2)-1
            tramos{end+1} = corte(:,j:j+1);
            metodo(end+1) = 1;
            T(end+1) = 5;
        end
    end

    % Retirada de la herramienta
    tramos{end+1} = W(:,end-1:end);
    metodo(end+1) = 1;
    T(end+1) = 2;
    offset = offset+size(W,2);
end

%% Tiempo de simulacion
to = 0;
th = 0.1;
limites = [to to+cumsum(T)];
tf = limites(end);
ts = to:th:tf;

%% Calculo de trayectorias deseadas
xd = zeros(size(ts));
yd = zeros(size(ts));
zd = zeros(size(ts));

dxd = zeros(size(ts));
dyd = zeros(size(ts));
dzd = zeros(size(ts));

for i = 1:length(ts)
    [xd(i),yd(i),zd(i),dxd(i),dyd(i),dzd(i)] = Trayectorias_deseadas(ts(i),tramos,metodo,T,limites);
end

fprintf('\nTrayectorias deseadas calculadas correctamente.\n')

%% Graficas de posicion, velocidad y aceleracion
% Calculo de aceleraciones
ddxd = gradient(dxd,th);
ddyd = gradient(dyd,th);
ddzd = gradient(dzd,th);

figure('Name','Posicion, velocidad y aceleracion')

% Posicion cartesiana
subplot(3,1,1)
plot(ts,xd*1000,ts,yd*1000,ts,zd*1000)
grid on
ylabel('mm')
legend('X','Y','Z')
% Velocidad cartesiana
subplot(3,1,2)
plot(ts,dxd*1000,ts,dyd*1000,ts,dzd*1000)
grid on
ylabel('mm/s')
% Aceleracion cartesiana
subplot(3,1,3)
plot(ts,ddxd*1000,ts,ddyd*1000,ts,ddzd*1000)
grid on
ylabel('mm/s^2')
xlabel('Tiempo [s]')
drawnow

%% Ejecutar trayectorias deseadas
% Matriz homogenea inicial
H = H_inicial;
H(1:3,1:3) = R;

% Posicion inicial de la trayectoria [mm]
H(1,4) = xd(1)*1000;
H(2,4) = yd(1)*1000;
H(3,4) = zd(1)*1000;

% Mover robot
fprintf('\nMoviendo el robot... \n')
robot.MoveJ(H);
fprintf('\nEjecutando trayectorias deseadas.\n')

for i = 2:length(ts)
    % Matriz homogenea deseada
    H(1,4) = xd(i)*1000;
    H(2,4) = yd(i)*1000;
    H(3,4) = zd(i)*1000;
    % Movimiento cartesiano
    robot.MoveL(H);
end

fprintf('\nTrayectorias ejecutadas correctamente.\n')

%% Resultados finales
estado_final = robot.Joints();
H_final = robot.Pose();

fprintf('\nConfiguracion angular final [grados]:\n')
disp(estado_final')
fprintf('Posicion cartesiana final [mm]:\n')
disp(H_final(1:3,4)')
fprintf('\n* Fin de planificacion de trayectorias *\n')

%% Funcion de trayectorias deseadas
function [xd,yd,zd,dxd,dyd,dzd] = Trayectorias_deseadas(t,tramos,metodo,T,limites)
    % Identificar el tramo correspondiente
    k = find(t <= limites(2:end)+1e-10,1,'first');
    if isempty(k)
        k = numel(T);
    end

    % Tiempo local del tramo
    tau = min(T(k),max(0,t-limites(k)));
    % Tiempo normalizado
    h = tau/T(k);
    % Polinomio quintico
    s = 10*h^3-15*h^4+6*h^5;
    % Primera derivada del polinomio
    ds = (30*h^2-60*h^3+30*h^4)/T(k);
    % Segunda derivada del polinomio
    dds = (60*h-180*h^2+120*h^3)/T(k)^2;
    % Objetivos del tramo
    W = tramos{k};
    % Metodo de planificacion
    m = metodo(k);

    %% METODO 1 - POLINOMIO QUINTICO
    if m == 1
        % Diferencia entre posicion inicial y final
        delta = W(:,end)-W(:,1);
        % Posicion deseada
        p = W(:,1)+delta*s;
        % Velocidad deseada
        v = delta*ds;
        % Aceleracion deseada
        acc = delta*dds;

    %% METODO 2 - CURVAS PARAMETRICAS
    else
        % Eliminar puntos consecutivos repetidos
        keep = [true, ...
            sqrt(sum(diff(W,1,2).^2,1))>1e-10];
        W = W(:,keep);
        % Parametrizacion por longitud de cuerda
        u = [0,cumsum(sqrt(sum(diff(W,1,2).^2,1)))];
        assert(numel(u)>=3 && u(end)>0, ...
            'Se requieren al menos 3 puntos distintos para la curva.');
        % Normalizacion del parametro
        u = u/u(end);
        s = max(0,min(1,s));
        % Inicializacion de variables
        p = zeros(3,1);
        v = zeros(3,1);
        acc = zeros(3,1);
       
        % Calculo para las coordenadas X, Y y Z
        for j = 1:3
            % Interpolacion cubica parametrica
            pp = pchip(u,W(j,:));
            % Coeficientes de la curva parametrica
            [br,co,L,ord,dim] = unmkpp(pp);
            % Primera derivada de la curva
            pp1 = mkpp(br,co(:,1:ord-1).* ...
                repmat(ord-1:-1:1,L,1),dim);
            % Segunda derivada de la curva
            pp2 = mkpp(br,co(:,1:ord-2).* ...
                repmat((ord-1:-1:2).*(ord-2:-1:1),L,1),dim);
            % Posicion deseada
            p(j) = ppval(pp,s);
            % Velocidad deseada mediante regla de la cadena
            v(j) = ppval(pp1,s)*ds;
            % Aceleracion deseada mediante regla de la cadena
            acc(j) = ppval(pp2,s)*ds^2 + ...
                     ppval(pp1,s)*dds;
        end
    end

    % Posiciones deseadas
    xd = p(1);
    yd = p(2);
    zd = p(3);
    % Velocidades deseadas
    dxd = v(1);
    dyd = v(2);
    dzd = v(3);

end