import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const outputDir = join(here, '..', 'assets', 'models');

const MATERIALS = [
  { name: 'MAT_Frame_Paint', color: [0.58, 1.0, 0.0, 1], metallic: 0.45, roughness: 0.28 },
  { name: 'MAT_Tire', color: [0.035, 0.04, 0.05, 1], metallic: 0.0, roughness: 0.82 },
  { name: 'MAT_Metal', color: [0.68, 0.73, 0.78, 1], metallic: 0.9, roughness: 0.22 },
  { name: 'MAT_Dark', color: [0.08, 0.09, 0.13, 1], metallic: 0.25, roughness: 0.45 },
  { name: 'MAT_Accent', color: [0.0, 0.9, 1.0, 1], metallic: 0.35, roughness: 0.25 },
];

function emptyGeometry() {
  return { positions: [], normals: [], indices: [] };
}

function addVertex(geometry, position, normal) {
  const index = geometry.positions.length / 3;
  geometry.positions.push(position[0], position[1], position[2]);
  geometry.normals.push(normal[0], normal[1], normal[2]);
  return index;
}

function addTube(geometry, start, end, radius, segments = 10) {
  const axis = [end[0] - start[0], end[1] - start[1], end[2] - start[2]];
  const length = Math.hypot(...axis);
  if (length < 1e-6) return;
  const d = axis.map((v) => v / length);
  let helper = Math.abs(d[2]) < 0.9 ? [0, 0, 1] : [0, 1, 0];
  let p = [
    d[1] * helper[2] - d[2] * helper[1],
    d[2] * helper[0] - d[0] * helper[2],
    d[0] * helper[1] - d[1] * helper[0],
  ];
  const pLength = Math.hypot(...p);
  p = p.map((v) => v / pLength);
  const q = [
    d[1] * p[2] - d[2] * p[1],
    d[2] * p[0] - d[0] * p[2],
    d[0] * p[1] - d[1] * p[0],
  ];

  const lower = [];
  const upper = [];
  for (let i = 0; i < segments; i += 1) {
    const angle = (i / segments) * Math.PI * 2;
    const cos = Math.cos(angle);
    const sin = Math.sin(angle);
    const normal = [
      p[0] * cos + q[0] * sin,
      p[1] * cos + q[1] * sin,
      p[2] * cos + q[2] * sin,
    ];
    lower.push(
      addVertex(
        geometry,
        [start[0] + normal[0] * radius, start[1] + normal[1] * radius, start[2] + normal[2] * radius],
        normal,
      ),
    );
    upper.push(
      addVertex(
        geometry,
        [end[0] + normal[0] * radius, end[1] + normal[1] * radius, end[2] + normal[2] * radius],
        normal,
      ),
    );
  }
  for (let i = 0; i < segments; i += 1) {
    const next = (i + 1) % segments;
    geometry.indices.push(lower[i], lower[next], upper[i]);
    geometry.indices.push(lower[next], upper[next], upper[i]);
  }
  for (let i = 1; i < segments - 1; i += 1) {
    geometry.indices.push(lower[0], lower[i + 1], lower[i]);
    geometry.indices.push(upper[0], upper[i], upper[i + 1]);
  }
}

function addBox(geometry, center, size) {
  const [cx, cy, cz] = center;
  const [sx, sy, sz] = size;
  const hx = sx / 2;
  const hy = sy / 2;
  const hz = sz / 2;
  const faces = [
    { normal: [1, 0, 0], corners: [[hx, -hy, -hz], [hx, hy, -hz], [hx, hy, hz], [hx, -hy, hz]] },
    { normal: [-1, 0, 0], corners: [[-hx, -hy, hz], [-hx, hy, hz], [-hx, hy, -hz], [-hx, -hy, -hz]] },
    { normal: [0, 1, 0], corners: [[-hx, hy, -hz], [-hx, hy, hz], [hx, hy, hz], [hx, hy, -hz]] },
    { normal: [0, -1, 0], corners: [[-hx, -hy, hz], [-hx, -hy, -hz], [hx, -hy, -hz], [hx, -hy, hz]] },
    { normal: [0, 0, 1], corners: [[-hx, -hy, hz], [hx, -hy, hz], [hx, hy, hz], [-hx, hy, hz]] },
    { normal: [0, 0, -1], corners: [[hx, -hy, -hz], [-hx, -hy, -hz], [-hx, hy, -hz], [hx, hy, -hz]] },
  ];
  for (const face of faces) {
    const base = geometry.positions.length / 3;
    for (const corner of face.corners) {
      addVertex(geometry, [cx + corner[0], cy + corner[1], cz + corner[2]], face.normal);
    }
    geometry.indices.push(base, base + 1, base + 2, base, base + 2, base + 3);
  }
}

function addTorus(geometry, center, majorRadius, minorRadius, radialSegments = 36, tubeSegments = 10) {
  const [cx, cy, cz] = center;
  for (let i = 0; i < radialSegments; i += 1) {
    const u = (i / radialSegments) * Math.PI * 2;
    const cosU = Math.cos(u);
    const sinU = Math.sin(u);
    for (let j = 0; j < tubeSegments; j += 1) {
      const v = (j / tubeSegments) * Math.PI * 2;
      const cosV = Math.cos(v);
      const sinV = Math.sin(v);
      const normal = [cosU * cosV, sinU * cosV, sinV];
      addVertex(
        geometry,
        [
          cx + (majorRadius + minorRadius * cosV) * cosU,
          cy + (majorRadius + minorRadius * cosV) * sinU,
          cz + minorRadius * sinV,
        ],
        normal,
      );
    }
  }
  for (let i = 0; i < radialSegments; i += 1) {
    const nextI = (i + 1) % radialSegments;
    for (let j = 0; j < tubeSegments; j += 1) {
      const nextJ = (j + 1) % tubeSegments;
      const a = i * tubeSegments + j;
      const b = nextI * tubeSegments + j;
      const c = nextI * tubeSegments + nextJ;
      const d = i * tubeSegments + nextJ;
      geometry.indices.push(a, b, d, b, c, d);
    }
  }
}

function buildBike(kind) {
  const geometries = Object.fromEntries(MATERIALS.map((material) => [material.name, emptyGeometry()]));
  const frame = geometries.MAT_Frame_Paint;
  const tire = geometries.MAT_Tire;
  const metal = geometries.MAT_Metal;
  const dark = geometries.MAT_Dark;
  const accent = geometries.MAT_Accent;

  const isMountain = kind === 'mountain';
  const isElectric = kind === 'electric';
  const wheelRadius = isMountain ? 0.42 : 0.36;
  const tireRadius = isMountain ? 0.062 : 0.048;
  const frameRadius = isMountain ? 0.046 : 0.038;
  const rear = [-0.72, wheelRadius, 0];
  const front = [0.72, wheelRadius, 0];
  const bottom = [0.0, 0.36, 0];
  const seatJoint = [-0.22, isMountain ? 0.82 : 0.88, 0];
  const headJoint = [0.46, isMountain ? 0.82 : 0.9, 0];

  addTorus(tire, [rear[0], rear[1], 0], wheelRadius, tireRadius);
  addTorus(tire, [front[0], front[1], 0], wheelRadius, tireRadius);
  addTorus(metal, [rear[0], rear[1], 0], wheelRadius - tireRadius * 1.4, 0.012);
  addTorus(metal, [front[0], front[1], 0], wheelRadius - tireRadius * 1.4, 0.012);

  for (const hub of [rear, front]) {
    addTube(metal, [hub[0], hub[1], -0.075], [hub[0], hub[1], 0.075], 0.045, 12);
    for (let i = 0; i < 8; i += 1) {
      const angle = (i / 8) * Math.PI * 2;
      const spokeEnd = [
        hub[0] + Math.cos(angle) * (wheelRadius - tireRadius * 1.5),
        hub[1] + Math.sin(angle) * (wheelRadius - tireRadius * 1.5),
        0,
      ];
      addTube(metal, [hub[0], hub[1], 0.018], spokeEnd, 0.006, 6);
      addTube(metal, [hub[0], hub[1], -0.018], spokeEnd, 0.006, 6);
    }
  }

  addTube(frame, rear, bottom, frameRadius);
  addTube(frame, rear, seatJoint, frameRadius);
  addTube(frame, seatJoint, bottom, frameRadius);
  addTube(frame, seatJoint, headJoint, frameRadius);
  addTube(frame, bottom, headJoint, frameRadius);
  addTube(frame, headJoint, front, frameRadius);

  addTube(metal, seatJoint, [-0.27, 1.14, 0], 0.024);
  addBox(dark, [-0.3, 1.18, 0], [0.3, 0.055, 0.16]);
  addTube(metal, headJoint, [0.56, 1.16, 0], 0.024);
  addTube(metal, [0.56, 1.16, -0.2], [0.56, 1.16, 0.2], 0.022);
  addTube(dark, [0.56, 1.16, -0.2], [0.64, 1.22, -0.2], 0.028);
  addTube(dark, [0.56, 1.16, 0.2], [0.64, 1.22, 0.2], 0.028);

  addTube(metal, bottom, [0.0, 0.36, 0.22], 0.035);
  addTube(metal, [0.0, 0.36, 0.22], [0.0, 0.36, -0.22], 0.035);
  addTube(dark, [0.0, 0.36, 0.24], [0.16, 0.36, 0.24], 0.018);

  addBox(accent, isElectric ? [0.02, 0.58, 0.08] : [0.08, 0.62, 0.06], isElectric ? [0.44, 0.16, 0.14] : [0.24, 0.08, 0.08]);

  if (isMountain) {
    addTube(tire, [headJoint[0], headJoint[1] + 0.16, -0.18], [headJoint[0], headJoint[1] + 0.16, 0.18], 0.018);
    addBox(dark, [-0.52, 0.72, 0], [0.22, 0.06, 0.12]);
  }
  if (isElectric) {
    addBox(dark, [-0.48, 0.46, 0], [0.22, 0.18, 0.16]);
    addTube(accent, [0.72, 0.8, 0], [0.72, 1.0, 0], 0.018);
  }

  return geometries;
}

function align(value) {
  return (value + 3) & ~3;
}

function buildGlb(kind) {
  const geometries = buildBike(kind);
  const buffers = [];
  let byteOffset = 0;
  const bufferViews = [];
  const accessors = [];
  const meshes = [];
  const nodes = [];

  function appendBuffer(data, target) {
    const aligned = align(byteOffset);
    while (byteOffset < aligned) {
      buffers.push(Buffer.from([0]));
      byteOffset += 1;
    }
    const viewIndex = bufferViews.length;
    bufferViews.push({ buffer: 0, byteOffset, byteLength: data.length, target });
    buffers.push(data);
    byteOffset += data.length;
    return viewIndex;
  }

  function addAccessor(array, type, componentType, target, minMax = false) {
    const typed =
      componentType === 5126 ? Float32Array.from(array) : Uint16Array.from(array);
    const viewIndex = appendBuffer(Buffer.from(typed.buffer), target);
    const count = array.length / (type === 'VEC3' ? 3 : 1);
    const accessor = { bufferView: viewIndex, componentType, count, type };
    if (minMax && type === 'VEC3') {
      const min = [Infinity, Infinity, Infinity];
      const max = [-Infinity, -Infinity, -Infinity];
      for (let i = 0; i < array.length; i += 3) {
        for (let axis = 0; axis < 3; axis += 1) {
          min[axis] = Math.min(min[axis], array[i + axis]);
          max[axis] = Math.max(max[axis], array[i + axis]);
        }
      }
      accessor.min = min;
      accessor.max = max;
    }
    accessors.push(accessor);
    return accessors.length - 1;
  }

  MATERIALS.forEach((material, materialIndex) => {
    const geometry = geometries[material.name];
    if (geometry.positions.length === 0) return;
    const positionAccessor = addAccessor(geometry.positions, 'VEC3', 5126, 34962, true);
    const normalAccessor = addAccessor(geometry.normals, 'VEC3', 5126, 34962);
    const indexAccessor = addAccessor(geometry.indices, 'SCALAR', 5123, 34963);
    const meshIndex = meshes.length;
    meshes.push({
      name: `${kind}_${material.name}`,
      primitives: [
        {
          attributes: { POSITION: positionAccessor, NORMAL: normalAccessor },
          indices: indexAccessor,
          material: materialIndex,
          mode: 4,
        },
      ],
    });
    nodes.push({ name: `${material.name}_node`, mesh: meshIndex });
  });

  const binary = Buffer.concat(buffers);
  const binPadding = align(binary.length) - binary.length;
  const binChunk = Buffer.concat([binary, Buffer.alloc(binPadding)]);

  const gltf = {
    asset: { version: '2.0', generator: 'VELORA model generator' },
    scene: 0,
    scenes: [{ nodes: nodes.map((_, index) => index) }],
    nodes,
    meshes,
    materials: MATERIALS.map((material) => ({
      name: material.name,
      doubleSided: true,
      pbrMetallicRoughness: {
        baseColorFactor: material.color,
        metallicFactor: material.metallic,
        roughnessFactor: material.roughness,
      },
    })),
    accessors,
    bufferViews,
    buffers: [{ byteLength: binChunk.length }],
  };

  let jsonText = JSON.stringify(gltf);
  const jsonPadding = align(Buffer.byteLength(jsonText)) - Buffer.byteLength(jsonText);
  jsonText += ' '.repeat(jsonPadding);
  const jsonChunk = Buffer.from(jsonText, 'utf8');

  const header = Buffer.alloc(12);
  header.writeUInt32LE(0x46546c67, 0);
  header.writeUInt32LE(2, 4);
  header.writeUInt32LE(12 + 8 + jsonChunk.length + 8 + binChunk.length, 8);

  const jsonHeader = Buffer.alloc(8);
  jsonHeader.writeUInt32LE(jsonChunk.length, 0);
  jsonHeader.writeUInt32LE(0x4e4f534a, 4);

  const binHeader = Buffer.alloc(8);
  binHeader.writeUInt32LE(binChunk.length, 0);
  binHeader.writeUInt32LE(0x004e4942, 4);

  return Buffer.concat([header, jsonHeader, jsonChunk, binHeader, binChunk]);
}

mkdirSync(outputDir, { recursive: true });
for (const kind of ['city', 'mountain', 'electric']) {
  const output = join(outputDir, `${kind}.glb`);
  writeFileSync(output, buildGlb(kind));
  console.log(`generated ${output}`);
}
