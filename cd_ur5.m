%% Cinematica Directa UR5
clear; clc; close all
fprintf('Programa que ejecuta la cinematica directa de un robot UR5\n\n')
pause(2)
fprintf('Calculando ... \n')
pause(2)

%% Defino constantes del robot (a,d,alpha)
pi = sym(pi);
a1 = 0;        d1 = 0.089159; alpha1 = pi/2;  %eslabón 1
a2 = -0.425;   d2 = 0;        alpha2 = 0;     %eslabón 2
a3 = -0.39225; d3 = 0;        alpha3 = 0;     %eslabón 3
a4 = 0;        d4 = 0.10915;  alpha4 = pi/2;  %eslabón 4
a5 = 0;        d5 = 0.09465;  alpha5 = -pi/2; %eslabón 5
a6 = 0;        d6 = 0.0823;   alpha6 = 0;     %eslabón 6

%% Defino la posición angular de cada articulación
%theta1 = deg2rad(0);
%theta2 = deg2rad(-90);
%theta3 = deg2rad(-90);
%theta4 = deg2rad(0);
%theta5 = deg2rad(90);
%theta6 = deg2rad(0);
%q = rad2deg([theta1 theta2 theta3 theta4 theta5 theta6]);

syms theta1 theta2 theta3 theta4 theta5 theta6 

%% Comienzo CD usando método DH
T01= [cos(theta1), -sin(theta1)*cos(alpha1),  sin(theta1)*sin(alpha1), a1*cos(theta1);
    sin(theta1),  cos(theta1)*cos(alpha1), -cos(theta1)*sin(alpha1), a1*sin(theta1);
    0,                sin(alpha1),              cos(alpha1),        d1;
    0,                    0,                        0,               1        ];

T12= [cos(theta2), -sin(theta2)*cos(alpha2),  sin(theta2)*sin(alpha2), a2*cos(theta2);
    sin(theta2),  cos(theta2)*cos(alpha2), -cos(theta2)*sin(alpha2), a2*sin(theta2);
    0,                sin(alpha2),              cos(alpha2),        d2;
    0,                    0,                        0,               1        ];

T23= [cos(theta3), -sin(theta3)*cos(alpha3),  sin(theta3)*sin(alpha3), a3*cos(theta3);
    sin(theta3),  cos(theta3)*cos(alpha3), -cos(theta3)*sin(alpha3), a3*sin(theta3);
    0,                sin(alpha3),              cos(alpha3),        d3;
    0,                    0,                        0,               1        ];

T34 = [cos(theta4), -sin(theta4)*cos(alpha4),  sin(theta4)*sin(alpha4), a4*cos(theta4);
    sin(theta4),  cos(theta4)*cos(alpha4), -cos(theta4)*sin(alpha4), a4*sin(theta4);
    0,                sin(alpha4),              cos(alpha4),        d4;
    0,                    0,                        0,               1        ];

T45 = [cos(theta5), -sin(theta5)*cos(alpha5),  sin(theta5)*sin(alpha5), a5*cos(theta5);
    sin(theta5),  cos(theta5)*cos(alpha5), -cos(theta5)*sin(alpha5), a5*sin(theta5);
    0,                sin(alpha5),              cos(alpha5),        d5;
    0,                    0,                        0,               1        ];

T56 = [cos(theta6), -sin(theta6)*cos(alpha6),  sin(theta6)*sin(alpha6), a6*cos(theta6);
    sin(theta6),  cos(theta6)*cos(alpha6), -cos(theta6)*sin(alpha6), a6*sin(theta6);
    0,                sin(alpha6),              cos(alpha6),        d6;
    0,                    0,                        0,               1        ];

T67 = [ 0, 0, 1, 0.278600;
        0, 1, 0, 0;
       -1, 0, 0, 0.088000;
        0, 0, 0, 1];

CD_UR5 = T01 * T12 * T23 * T34 * T45 * T56 * T67;
fprintf('Cinematica directa calculada ... \n')
pause(1)

%% Extraigo los datos de posición cartesiana
x = CD_UR5(1,4);
y = CD_UR5(2,4);
z = CD_UR5(3,4);

fprintf('La posición cartesiana x es:\n')
disp(x)
fprintf('La posición cartesiana y es:\n')
disp(y)
fprintf('La posición cartesiana z es:\n')
disp(z)

%% 5. Construcción del Jacobiano Geométrico (6x6)
% Parte lineal (Jl)
j11 = diff(x,theta1); j12 = diff(x,theta2); j13 = diff(x,theta3); j14 = diff(x,theta4); j15 = diff(x,theta5); j16 = diff(x,theta6);
j21 = diff(y,theta1); j22 = diff(y,theta2); j23 = diff(y,theta3); j24 = diff(y,theta4); j25 = diff(y,theta5); j26 = diff(y,theta6);
j31 = diff(z,theta1); j32 = diff(z,theta2); j33 = diff(z,theta3); j34 = diff(z,theta4); j35 = diff(z,theta5); j36 = diff(z,theta6);

Jl = [j11, j12, j13, j14, j15, j16;
      j21, j22, j23, j24, j25, j26;
      j31, j32, j33, j34, j35, j36];

% Parte angular (Jw)
T02 = T01 * T12;
T03 = T02 * T23;
T04 = T03 * T34;
T05 = T04 * T45;

z0 = [0; 0; 1];
z1 = T01(1:3, 3);
z2 = T02(1:3, 3);
z3 = T03(1:3, 3);
z4 = T04(1:3, 3);
z5 = T05(1:3, 3);

Jw = [z0, z1, z2, z3, z4, z5];

% Jacobiano completo
J = [Jl; Jw];

Jw = [z0, z1, z2, z3, z4, z5];

% Jacobiano completo
J = [Jl; Jw];
