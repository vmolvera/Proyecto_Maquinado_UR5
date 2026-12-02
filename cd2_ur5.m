%% Cinematica Directa UR5
clear; clc; close all
fprintf('Programa que ejecuta la cinematica directa de un robot UR5\n\n')
pause(2)
fprintf('Calculando ... \n')
pause(2)

%% Defino constantes del robot (a,d,alpha)
pi_sym = sym(pi);
a1 = 0;        d1 = 0.089159; alpha1 = pi_sym/2;  %eslabón 1
a2 = -0.425;   d2 = 0;        alpha2 = 0;     %eslabón 2
a3 = -0.39225; d3 = 0;        alpha3 = 0;     %eslabón 3
a4 = 0;        d4 = 0.10915;  alpha4 = pi_sym/2;  %eslabón 4
a5 = 0;        d5 = 0.09465;  alpha5 = -pi_sym/2; %eslabón 5
a6 = 0;        d6 = 0.0823;   alpha6 = 0;     %eslabón 6

%% Defino la posición angular de cada articulación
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

CD_UR5 = T01 * T12 * T23 * T34 * T45 * T56;
fprintf('Cinematica directa calculada ... \n')
pause(1)

%% Extraigo los datos de posición cartesiana
x = CD_UR5(1,4);
y = CD_UR5(2,4);
z = CD_UR5(3,4);

%% Construyo el Jacobiano
%Fila 1 del jacobiano
j11 = diff(x,theta1); j12 = diff(x,theta2); j13= diff(x,theta3); j14 = diff(x,theta4); j15 = diff(x,theta5); j16= diff(x,theta6);
%Fila 2 del jacobiano
j21 = diff(y,theta1); j22 = diff(y,theta2); j23= diff(y,theta3); j24 = diff(y,theta4); j25 = diff(y,theta5); j26= diff(y,theta6);
%Fila 3 del jacobiano
j31 = diff(z,theta1); j32 = diff(z,theta2); j33= diff(z,theta3); j34 = diff(z,theta4); j35 = diff(z,theta5); j36= diff(z,theta6);


%% Matriz Jacobiana del UR5 (3x6)
% Velocidades articulares -> Velocidad lineal del efector final
Jv = [j11 j12 j13 j14 j15 j16;
     j21 j22 j23 j24 j25 j26;
     j31 j32 j33 j34 j35 j36];

fprintf('\nJacobiano del UR5 calculado correctamente\n')

%% Calculo las transformaciones acumuladas
T02 = T01 * T12;
T03 = T02 * T23;
T04 = T03 * T34;
T05 = T04 * T45;
T06 = CD_UR5;

%% Extraigo los ejes Z de cada articulacion
% Todas las articulaciones del UR5 son rotacionales.
z0 = [0; 0; 1];
z1 = T01(1:3,3);
z2 = T02(1:3,3);
z3 = T03(1:3,3);
z4 = T04(1:3,3);
z5 = T05(1:3,3);

%% Construyo el Jacobiano angular (3x6)
Jw = [z0 z1 z2 z3 z4 z5];

%% Construyo el Jacobiano geometrico completo (6x6)
J = [Jv;
     Jw];

%% Datos de RoboDK para un objetivo IBERO
% Sustituye los ángulos de prueba por J1...J6 del objetivo en grados.
q_deg = [0 -90 -90 0 90 0];

% Matrices homogéneas 4x4 en milímetros. Cambia [] por la matriz completa.
% T6_TCP: pose de Fresa_IBERO respecto a la brida del UR5.
T6_TCP_mm = [];
% Tbase_placa: pose del marco de trabajo respecto a la base del UR5.
Tbase_placa_mm = [];
% Opcional: pose de ese mismo objetivo respecto al marco de trabajo,
% con Fresa_IBERO como herramienta activa.
Tplaca_TCP_RoboDK_mm = [];

%% Evaluacion numerica
angulos = deg2rad(q_deg);
variables = [theta1 theta2 theta3 theta4 theta5 theta6];

CD_num = double(subs(CD_UR5, variables, angulos));
Jv_num = double(subs(Jv, variables, angulos));
Jw_num = double(subs(Jw, variables, angulos));
J_num = double(subs(J, variables, angulos));

%% Resultados
fprintf('\nPosicion cartesiana del UR5:\n')
fprintf('X = %.6f [m]\n', CD_num(1,4))
fprintf('Y = %.6f [m]\n', CD_num(2,4))
fprintf('Z = %.6f [m]\n', CD_num(3,4))

fprintf('\nMatriz de transformacion homogenea:\n')
disp(CD_num)

CD_num_mm = CD_num;
CD_num_mm(1:3,4) = CD_num_mm(1:3,4)*1000;

fprintf('\nMatriz homogenea en milimetros:\n')
disp(CD_num_mm)

fprintf('\nMatriz Jacobiana geometrica de la brida (6x6):\n')
disp(J_num)

fprintf('\nCalculo finalizado correctamente.\n')

%% Pose de la punta de la fresa
if isempty(T6_TCP_mm) || isempty(Tbase_placa_mm)
    fprintf('\nPara calcular el TCP en la placa, carga T6_TCP_mm y Tbase_placa_mm.\n')
else
    validateattributes(T6_TCP_mm, {'numeric'}, {'real','finite','size',[4 4]})
    validateattributes(Tbase_placa_mm, {'numeric'}, {'real','finite','size',[4 4]})
    Tbase_TCP_mm = CD_num_mm * T6_TCP_mm;
    Tplaca_TCP_mm = Tbase_placa_mm \ Tbase_TCP_mm;

    fprintf('\nPose del TCP respecto a la placa [mm]:\n')
    disp(Tplaca_TCP_mm)

    if ~isempty(Tplaca_TCP_RoboDK_mm)
        validateattributes(Tplaca_TCP_RoboDK_mm, {'numeric'}, {'real','finite','size',[4 4]})
        delta_pos_mm = Tplaca_TCP_mm(1:3,4) - Tplaca_TCP_RoboDK_mm(1:3,4);
        R_rel = Tplaca_TCP_RoboDK_mm(1:3,1:3).' * Tplaca_TCP_mm(1:3,1:3);
        cos_error = (trace(R_rel) - 1) / 2;
        error_orientacion_deg = acosd(max(-1, min(1, cos_error)));

        fprintf('Error de posición del TCP: %.6f mm\n', norm(delta_pos_mm))
        fprintf('Error de orientación del TCP: %.6f grados\n', error_orientacion_deg)
    end
end

