"""Reproduce Maquinado IBERO y dibuja el surco sobre el mismo bloque."""
from math import ceil, floor
from time import monotonic, sleep

from robodk.robolink import (
    COLLISION_OFF, ITEM_TYPE_FRAME, ITEM_TYPE_OBJECT, ITEM_TYPE_PROGRAM,
    ITEM_TYPE_ROBOT, ITEM_TYPE_TOOL, RUNMODE_SIMULATE, Robolink,
)
from robodk.robomath import Mat, invH

RADIUS_MM = 2.0
DEPTH_MM = 1.0
X_MIN, X_MAX = -100, 100
Y_MIN, Y_MAX = -50, 50
THICKNESS_MM = 20
FRAME_INTERVAL_S = 0.027
MESH_INTERVAL_S = 0.09


class RoboDKConnection(Robolink):
    def _rec_int(self):
        # TCP puede entregar los cuatro bytes del estado en lecturas separadas.
        response = bytearray()
        while len(response) < 4:
            fragment = self.COM.recv(4 - len(response))
            if not fragment:
                raise ConnectionError("RoboDK cerró la conexión con la macro.")
            response.extend(fragment)
        return int.from_bytes(response, "big", signed=True)


def quad(triangles, a, b, c, d):
    triangles.extend((a, b, c, a, c, d))


class Plate:
    def __init__(self, rdk, block, surface):
        self.rdk = rdk
        self.block = block
        self.block_from_surface = invH(block.PoseAbs()) * surface.PoseAbs()
        self.color = block.Color()
        self.cut = set()

    def cut_segment(self, start, end):
        x0, y0 = start[:2]
        x1, y1 = end[:2]
        dx, dy = x1-x0, y1-y0
        length2 = dx*dx + dy*dy
        previous_count = len(self.cut)
        for y in range(max(Y_MIN, floor(min(y0, y1)-RADIUS_MM)),
                       min(Y_MAX, ceil(max(y0, y1)+RADIUS_MM))):
            for x in range(max(X_MIN, floor(min(x0, x1)-RADIUS_MM)),
                           min(X_MAX, ceil(max(x0, x1)+RADIUS_MM))):
                px, py = x+0.5-x0, y+0.5-y0
                progress = (px*dx + py*dy)/length2 if length2 else 0
                progress = max(0, min(1, progress))
                if (px-progress*dx)**2 + (py-progress*dy)**2 < RADIUS_MM**2:
                    self.cut.add((x, y))
        return previous_count != len(self.cut)

    def refresh(self):
        top, groove, sides = [], [], []
        for y in range(Y_MIN, Y_MAX):
            left = X_MIN
            cut = (left, y) in self.cut
            for x in range(X_MIN+1, X_MAX+1):
                next_cut = (x, y) in self.cut
                if x == X_MAX or next_cut != cut:
                    z = -DEPTH_MM if cut else 0
                    quad(groove if cut else top, (left,y,z), (x,y,z),
                         (x,y+1,z), (left,y+1,z))
                    left, cut = x, next_cut

        for x, y in self.cut:
            edges = (
                ((x,y-1),(x,y),(x+1,y)),
                ((x+1,y),(x+1,y),(x+1,y+1)),
                ((x,y+1),(x+1,y+1),(x,y+1)),
                ((x-1,y),(x,y+1),(x,y)),
            )
            for neighbor, a, b in edges:
                if neighbor not in self.cut:
                    quad(groove, (*b,0), (*a,0), (*a,-DEPTH_MM), (*b,-DEPTH_MM))

        corners = [(X_MIN,Y_MIN), (X_MAX,Y_MIN), (X_MAX,Y_MAX), (X_MIN,Y_MAX)]
        bottom = -THICKNESS_MM
        for a, b in zip(corners, corners[1:]+corners[:1]):
            quad(sides, (*a,0), (*a,bottom), (*b,bottom), (*b,0))
        quad(sides, *[(*p,bottom) for p in reversed(corners)])

        material = []
        for triangles, shade in ((top, 1.0), (sides, 0.85), (groove, 0.46)):
            if triangles:
                points = Mat([self.block_from_surface * list(p) for p in triangles]).tr()
                material.extend((points, [v*shade for v in self.color[:3]]+[1.0]))
        self.rdk.AddShape(material, self.block, True)
        self.block.setVisible(True, False)


def main():
    rdk = RoboDKConnection()
    robot = rdk.Item("UR5", ITEM_TYPE_ROBOT)
    tool = rdk.Item("Fresa_IBERO", ITEM_TYPE_TOOL)
    surface = rdk.Item("Superficie ", ITEM_TYPE_FRAME)
    block = rdk.Item("Bloque_IBERO", ITEM_TYPE_OBJECT)
    program = rdk.Item("Maquinado IBERO", ITEM_TYPE_PROGRAM)
    if not all(item.Valid() for item in (robot, tool, surface, block, program)):
        raise RuntimeError("Abre la estación del proyecto IBERO antes de simular.")

    rdk.setRunMode(RUNMODE_SIMULATE)
    robot.setPoseFrame(surface)
    robot.setPoseTool(tool)
    message, samples, status = program.InstructionListJoints(
        mm_step=2, deg_step=3, collision_check=COLLISION_OFF,
    )
    if status < 0 or samples.size(1) == 0:
        raise RuntimeError(message)

    plate = Plate(rdk, block, surface)
    tcp = tool.PoseTool()
    surface_from_base = invH(surface.PoseAbs()) * robot.PoseAbs()
    plate.refresh()
    animate(robot, samples, plate, surface_from_base, tcp)


def animate(robot, samples, plate, surface_from_base, tcp):
    # RoboDK repinta al cambiar las articulaciones o la malla. Se agrupan
    # los cambios de la pieza y se guarda también el último tramo.
    previous_cut = None
    pending_mesh = False
    next_mesh_at = monotonic() + MESH_INTERVAL_S
    for sample in samples:
        joints = sample[:6]
        position = (surface_from_base * robot.SolveFK(joints) * tcp).Pos()
        robot.setJoints(joints)
        if position[2] < -0.001:
            start = position if previous_cut is None else previous_cut
            pending_mesh = plate.cut_segment(start, position) or pending_mesh
            previous_cut = position
        else:
            previous_cut = None

        now = monotonic()
        if pending_mesh and now >= next_mesh_at:
            plate.refresh()
            next_mesh_at = monotonic() + MESH_INTERVAL_S
            pending_mesh = False
        sleep(FRAME_INTERVAL_S)

    if pending_mesh:
        plate.refresh()


if __name__ == "__main__":
    try:
        main()
    except (ConnectionError, TimeoutError) as error:
        raise SystemExit(
            "RoboDK interrumpio la comunicacion con el grabado. "
            "Revisa el estado de la API en Ayuda > Licencia."
        ) from error
