%% Cinematica Inversa UR5
clear; clc; close all
fprintf('Programa que ejecuta la cinematica inversa de un robot UR5\n\n')
pause(2)
fprintf('Calculando ... \n')
pause(2)

%% Configuracion inicial (semilla)
q_start = deg2rad([36.4611, -135.0902, -84.4959, 39.5861, -36.4611, 90.0000]);

%% Parametros optimizacion 
max_iter = 1000;
tol = 1e-8;
mu = 1e-3; 
q = q_start(:);

%% Poses deseadas
% Pose del marco Superficie respecto a la base del UR5
Superficie = [0, -1, 0,  0.550;
              1,  0, 0,  0.100;
              0,  0, 1, -0.0944;
              0,  0, 0,  1];

% Transformación de la brida a la punta de la fresa 
EF = [ 0, 0, 1, 0.2786;
       0, 1, 0, 0;
      -1, 0, 0, 0.088;
       0, 0, 0, 1];

% Pose1 - I_C
p1 = [-0.075; -0.025; -0.001];
R1 = [1,  0,  0;
      0, -1,  0;
      0,  0, -1];

% Pose2 - Aproximacion
p2 = [0; 0; 0.050];
beta = deg2rad(20);
Ry = [ cos(beta), 0, sin(beta);
       0,         1, 0;
      -sin(beta), 0, cos(beta)];
R2 = R1 * Ry;

%% Almacenamiento de resultados
Q_resultados = zeros(6,2);
errores_pos = zeros(1,2);
errores_rot = zeros(1,2);
tiempos = zeros(1,2);
iteraciones_total = zeros(1,2);

%% Resolver ambas poses
for poseElegida = 1:2

    % Reiniciar semilla y amortiguamiento
    q = q_start(:);
    mu = 1e-3;


switch poseElegida
    case 1
        nombrePose = 'I_C';
        T_superficie_TCP_d = [R1, p1; 0, 0, 0, 1];
    case 2
        nombrePose = 'Aproximacion';
        T_superficie_TCP_d = [R2, p2; 0, 0, 0, 1];
    otherwise
        error('Error');
end

% Convertir el objetivo de la punta en un objetivo para la brida.
T_base_TCP_d = Superficie * T_superficie_TCP_d;
T_base_brida_d = T_base_TCP_d / EF;

xd = T_base_brida_d(1,4);
yd = T_base_brida_d(2,4);
zd = T_base_brida_d(3,4);
rvd_deg = rad2deg(rotationToURVector(T_base_brida_d(1:3,1:3)));

fprintf('Pose seleccionada: %s\n', nombrePose);

%% Iniciar medicion de tiempo
tic; 
iteraciones = 0;

for i = 1:max_iter
    % Llamada a la función de cinemática y error
    [error_actual, ep, ew_vec, J, xf, yf, zf, Rf] = funcionCD_UR5_IK_Engine(q, xd, yd, zd, rvd_deg);
    
    if error_actual < tol
        break;
    end

    iteraciones = i; 
    
    % Vector de error completo (6x1)
    e_vector = [ep; ew_vec];
    
    % Cálculo de Levenberg-Marquardt
    A = J' * J + mu * eye(6);
    g = J' * e_vector;
    dq = A \ g;
    
    q_new = q + dq;
    
    % Evaluar mejora
    [error_nuevo, ~, ~, ~, ~, ~, ~, ~] = funcionCD_UR5_IK_Engine(q_new, xd, yd, zd, rvd_deg);
    
    if error_nuevo < error_actual
        q = q_new;
        mu = mu / 10; % Aceptar paso
    else
        mu = mu * 10; % Rechazar paso
    end
end

%% Finalizar medicion de tiempo 
tiempo_computo = toc; 

%% Procesamiento resultados finales
% Verificar la última configuración articular aceptada.
[error_actual, ~, ~, ~, xf, yf, zf, Rf] = ...
    funcionCD_UR5_IK_Engine(q, xd, yd, zd, rvd_deg);

if ~isfinite(error_actual) || error_actual >= tol
    error('La pose %s no convergió. Error final: %.3e.', ...
          nombrePose, error_actual);
end

% Pose alcanzada de la punta respecto al marco Superficie.
T_base_brida_f = [Rf, [xf; yf; zf]; 0, 0, 0, 1];
T_superficie_TCP_f = Superficie \ (T_base_brida_f * EF);

p_d_mm = 1000 * T_superficie_TCP_d(1:3,4);
p_f_mm = 1000 * T_superficie_TCP_f(1:3,4);
errorPos_mm = norm(p_d_mm - p_f_mm);

% Ángulo entre la orientación deseada y la alcanzada.
Rrel = T_superficie_TCP_d(1:3,1:3) * T_superficie_TCP_f(1:3,1:3).';
v = [Rrel(3,2) - Rrel(2,3);
     Rrel(1,3) - Rrel(3,1);
     Rrel(2,1) - Rrel(1,2)] / 2;
errorRot_deg = atan2d(norm(v), (trace(Rrel) - 1)/2);

if errorPos_mm > 1000 * tol || errorRot_deg > rad2deg(tol)
    error('La pose alcanzada por el TCP supera la tolerancia.');
end

q_deg = rad2deg(q);

%% Impresión de resultados
fprintf('\n--- RESULTADOS ---\n');
fprintf('Pose: %s\n', nombrePose);
fprintf('Iteraciones: %d\n', iteraciones);
fprintf('Tiempo de cálculo: %.4f s\n', tiempo_computo);
fprintf('Error final del algoritmo: %.3e\n', error_actual);

fprintf('\nTCP deseado en la placa [mm]:   [%.4f, %.4f, %.4f]\n', p_d_mm);
fprintf('TCP alcanzado en la placa [mm]: [%.4f, %.4f, %.4f]\n', p_f_mm);
fprintf('Error de posición del TCP: %.3e mm\n', errorPos_mm);
fprintf('Error de orientación del TCP: %.3e grados\n', errorRot_deg);

fprintf('\nConfiguración articular [grados]:\n');
fprintf('[%.4f, %.4f, %.4f, %.4f, %.4f, %.4f]\n', q_deg);

%% Guardar resultados de cada pose
Q_resultados(:,poseElegida) = q_deg;
errores_pos(poseElegida) = errorPos_mm;
errores_rot(poseElegida) = errorRot_deg;
tiempos(poseElegida) = tiempo_computo;
iteraciones_total(poseElegida) = iteraciones;

end

%% Mover robot
RDK = Robolink;
path = RDK.getParam('PATH_LIBRARY');
RDK.ItemList();
robot = RDK.Item('UR5');

fprintf('Robot configurado:\t %s \n', robot.Name())

%% Pose 1 - I_C
pause(2);
fprintf('Moviendo el robot a la Pose 1 - I_C...\n')

robot.setJoints(Q_resultados(:,1).');
estado_pose1 = robot.Joints();

pause(5);

%% Pose 2 - Aproximacion
fprintf('Moviendo el robot a la Pose 2 - Aproximacion...\n')

robot.setJoints(Q_resultados(:,2).');
estado_pose2 = robot.Joints();
%% FUNCIÓN 
function [error_f, ep, ew_vec, J, xrobot, yrobot, zrobot, R] = funcionCD_UR5_IK_Engine(var, xd, yd, zd, rvd_deg)
    q1=var(1); q2=var(2); q3=var(3); q4=var(4); q5=var(5); q6=var(6);

    % Parametros DH - UR5 
    d = [0.089159, 0, 0, 0.10915, 0.09465, 0.0823];
    a = [0, -0.425, -0.39225, 0, 0, 0];
    alp = [pi/2, 0, 0, pi/2, -pi/2, 0];
    
    % Matrices DH
    T = eye(4); T_stack = cell(1,6);
    qs = [q1,q2,q3,q4,q5,q6];
    for j=1:6
        ct=cos(qs(j)); st=sin(qs(j)); ca=cos(alp(j)); sa=sin(alp(j));
        Aj = [ct -st*ca st*sa a(j)*ct; st ct*ca -ct*sa a(j)*st; 0 sa ca d(j); 0 0 0 1];
        T = T * Aj; T_stack{j} = T;
    end
    
    xrobot=T(1,4); yrobot=T(2,4); zrobot=T(3,4); R=T(1:3,1:3);

    % Jacobiano Geométrico 
    J = zeros(6,6); o_n = T(1:3,4);
    z_p = [0;0;1]; o_p = [0;0;0];
    J(:,1) = [cross(z_p, o_n - o_p); z_p];
    for j=2:6
        J(:,j) = [cross(T_stack{j-1}(1:3,3), o_n - T_stack{j-1}(1:3,4)); T_stack{j-1}(1:3,3)];
    end

    % Error de Posición
    ep = [xd-xrobot; yd-yrobot; zd-zrobot];
    
    % Error de Orientación (Vectorial para compatibilidad con J)
    Rd = urVectorToRotation(deg2rad(rvd_deg));
    ew_vec = 0.5 * (cross(R(:,1), Rd(:,1)) + cross(R(:,2), Rd(:,2)) + cross(R(:,3), Rd(:,3)));

    % Error escalar para control
    error_f = norm(ep) + norm(ew_vec);

    if det(J)==0
        error_f = norm(ep) + norm(ew_vec)+1000;
        disp('Singularidad')
    else
        error_f = norm(ep) + norm(ew_vec);
    end
end

function R = urVectorToRotation(rv)
    theta = norm(rv);
    if theta < eps, R = eye(3); return; end
    u = rv / theta;
    Ux = [0 -u(3) u(2); u(3) 0 -u(1); -u(2) u(1) 0];
    R = eye(3) + sin(theta) * Ux + (1 - cos(theta)) * (Ux * Ux);
end

function ur_rotation_vector = rotationToURVector(R)
    axang = rotm2axang(R);
    ur_rotation_vector = axang(1:3) * axang(4);
end