%% Control Cinematico UR5 con la fresa
clear; clc; close all
fprintf('Programa que ejecuta el control cinematico de un robot UR5\n\n')
pause(2)
fprintf('Calculando ... \n')
pause(2)

%% Condiciones iniciales del robot
q1i = deg2rad(0);
q2i = deg2rad(-90);
q3i = deg2rad(-90);
q4i = deg2rad(0);
q5i = deg2rad(90);
q6i = deg2rad(0);

qi = [q1i; q2i; q3i; q4i; q5i; q6i];

%% Vector de tiempo de simulacion
ti = 0;
h = 0.1;
tf = 35;

ts = [ti:h:tf];

%% Solucion utilizando Runge-Kutta 4-5 orden
[t, q] = ode45(@cc_UR5_TCP, ts, qi);
q(2,:)

%% RoboDK
RDK = Robolink; %Hacemos la conexión Matlab-RoboDK
path = RDK.getParam('PATH_LIBRARY'); %Configuración de librería
RDK.ItemList(); %Para visualizar todos los elementos disponibles en RoboDK
robot=RDK.Item('UR5'); % Seleccionamos el UR5 de la estación
fprintf('Robot configurado:\t %s \n', robot.Name()) %imprimimos para asegurarnos que configuramos adecuadamente

for i=1:10:length(t)
    robot.MoveJ(rad2deg(q(i,:)));
end
robot.MoveJ(rad2deg(q(end,:)));

%% Funciones para solucion
function dq = cc_UR5_TCP(t,q)

% Ángulos articulares en radianes
q1 = q(1); q2 = q(2); q3 = q(3); q4 = q(4); q5 = q(5); q6 = q(6);
q23 = q2 + q3;
q234 = q23 + q4;

%% Cinemática directa del TCP
% Parámetros DH no nulos en metros del script cd_ur5.m.
d1 = 0.089159;
a2 = -0.425;
a3 = -0.39225;
d4 = 0.10915;
d5 = 0.09465;
d6 = 0.0823;

% Cuarta columna de T67: desplazamiento de la fresa en el marco 6.
tcpX = 0.278600;
tcpZ = 0.088000;

% Componentes de la muñeca y la fresa en los ejes del marco 4.
u = tcpX*cos(q6)*cos(q5) - (d6 + tcpZ)*sin(q5);
v = d4 + tcpX*cos(q6)*sin(q5) + (d6 + tcpZ)*cos(q5);
w = d5 - tcpX*sin(q6);

rho = a2*cos(q2) + a3*cos(q23) + u*cos(q234) + w*sin(q234);
x = cos(q1)*rho + sin(q1)*v;
y = sin(q1)*rho - cos(q1)*v;
z = d1 + a2*sin(q2) + a3*sin(q23) + u*sin(q234) - w*cos(q234);
X = [x; y; z];

%% Jacobiano de posición del TCP
% Derivadas de las contribuciones de la muñeca y la fresa.
rho4 = -u*sin(q234) + w*cos(q234);
z4 = u*cos(q234) + w*sin(q234);
u5 = d4 - v;
v5 = u;
u6 = -tcpX*sin(q6)*cos(q5);
v6 = -tcpX*sin(q6)*sin(q5);
w6 = -tcpX*cos(q6);
rho6 = u6*cos(q234) + w6*sin(q234);

j11 = -y;
j12 = cos(q1)*(-a2*sin(q2) - a3*sin(q23) + rho4);
j13 = cos(q1)*(-a3*sin(q23) + rho4);
j14 = cos(q1)*rho4;
j15 = cos(q1)*u5*cos(q234) + sin(q1)*v5;
j16 = cos(q1)*rho6 + sin(q1)*v6;

j21 = x;
j22 = sin(q1)*(-a2*sin(q2) - a3*sin(q23) + rho4);
j23 = sin(q1)*(-a3*sin(q23) + rho4);
j24 = sin(q1)*rho4;
j25 = sin(q1)*u5*cos(q234) - cos(q1)*v5;
j26 = sin(q1)*rho6 - cos(q1)*v6;

j31 = 0;
j32 = a2*cos(q2) + a3*cos(q23) + z4;
j33 = a3*cos(q23) + z4;
j34 = z4;
j35 = u5*sin(q234);
j36 = u6*sin(q234) - w6*cos(q234);

J = [j11 j12 j13 j14 j15 j16
     j21 j22 j23 j24 j25 j26
     j31 j32 j33 j34 j35 j36];

%% Pseudoinversa del Jacobiano de posición (3x6)
J_inv = pinv(J);

%% Punto deseado
xd = 0.5;
yd = 0.5;
zd = 0.5;
Xd = [xd; yd; zd];

%% Velocidad deseada
dXd = [0; 0; 0];

%% Matriz de ganancia
kx = 1; ky = 1; kz=1;
K =  [kx 0  0;
      0  ky 0;
      0  0  kz];

%% Control cinemático
dq = J_inv * (dXd - K * (X - Xd));
end
