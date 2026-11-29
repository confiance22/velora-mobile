import { deflateSync } from 'node:zlib';
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const OUT_DIR = join(dirname(fileURLToPath(import.meta.url)), '..', 'assets', 'images');
const SIZE = 1024;
const SCALE = 2;
const CANVAS = SIZE * SCALE;

const MIDNIGHT = [0x0b, 0x0b, 0x14, 255];
const LIME = [0xc6, 0xff, 0x00, 255];
const ORANGE = [0xff, 0x5a, 0x1f, 255];
const VIOLET = [0x7c, 0x3a, 0xed, 255];
const AQUA = [0x00, 0xe5, 0xff, 255];

function blank() {
  return Buffer.alloc(CANVAS * CANVAS * 4);
}

function setPixel(buffer, x, y, color) {
  if (x < 0 || y < 0 || x >= CANVAS || y >= CANVAS) return;
  const index = (y * CANVAS + x) * 4;
  buffer[index] = color[0];
  buffer[index + 1] = color[1];
  buffer[index + 2] = color[2];
  buffer[index + 3] = color[3];
}

function fillRoundedRect(buffer, x0, y0, x1, y1, radius, color) {
  const r2 = radius * radius;
  for (let y = y0; y < y1; y++) {
    for (let x = x0; x < x1; x++) {
      const dx = Math.max(x0 + radius - x, 0, x - (x1 - radius - 1));
      const dy = Math.max(y0 + radius - y, 0, y - (y1 - radius - 1));
      if (dx * dx + dy * dy <= r2) setPixel(buffer, x, y, color);
    }
  }
}

function fillCircle(buffer, cx, cy, radius, color) {
  const r2 = radius * radius;
  for (let y = Math.max(0, cy - radius); y < Math.min(CANVAS, cy + radius + 1); y++) {
    for (let x = Math.max(0, cx - radius); x < Math.min(CANVAS, cx + radius + 1); x++) {
      if ((x - cx) ** 2 + (y - cy) ** 2 <= r2) setPixel(buffer, x, y, color);
    }
  }
}

function strokeCircle(buffer, cx, cy, radius, width, color, start, end) {
  const outer = (radius + Math.floor(width / 2)) ** 2;
  const inner = Math.max(0, radius - Math.floor(width / 2)) ** 2;
  const limit = radius + width;
  for (let y = Math.max(0, cy - limit); y < Math.min(CANVAS, cy + limit + 1); y++) {
    for (let x = Math.max(0, cx - limit); x < Math.min(CANVAS, cx + limit + 1); x++) {
      const dist = (x - cx) ** 2 + (y - cy) ** 2;
      if (dist < inner || dist > outer) continue;
      const angle = (Math.atan2(y - cy, x - cx) + Math.PI * 2) % (Math.PI * 2);
      const inside = start <= end ? angle >= start && angle <= end : angle >= start || angle <= end;
      if (inside) setPixel(buffer, x, y, color);
    }
  }
}

function pointInPolygon(x, y, points) {
  let inside = false;
  for (let i = 0, j = points.length - 1; i < points.length; j = i++) {
    const [x1, y1] = points[i];
    const [x2, y2] = points[j];
    if ((y1 > y) !== (y2 > y) && x < ((x2 - x1) * (y - y1)) / (y2 - y1) + x1) {
      inside = !inside;
    }
  }
  return inside;
}

function fillPolygon(buffer, points, color) {
  const xs = points.map((point) => point[0]);
  const ys = points.map((point) => point[1]);
  const minX = Math.max(0, Math.min(...xs));
  const maxX = Math.min(CANVAS, Math.max(...xs) + 1);
  const minY = Math.max(0, Math.min(...ys));
  const maxY = Math.min(CANVAS, Math.max(...ys) + 1);
  for (let y = minY; y < maxY; y++) {
    for (let x = minX; x < maxX; x++) {
      if (pointInPolygon(x, y, points)) setPixel(buffer, x, y, color);
    }
  }
}

function crc32(buffer) {
  let crc = 0xffffffff;
  for (const byte of buffer) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit++) {
      crc = (crc >>> 1) ^ (0xedb88320 & -(crc & 1));
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function chunk(tag, data) {
  const type = Buffer.from(tag, 'ascii');
  const length = Buffer.alloc(4);
  length.writeUInt32BE(data.length, 0);
  const checksum = Buffer.alloc(4);
  checksum.writeUInt32BE(crc32(Buffer.concat([type, data])), 0);
  return Buffer.concat([length, type, data, checksum]);
}

function downsample(buffer) {
  const rows = [];
  for (let y = 0; y < SIZE; y++) {
    const row = Buffer.alloc(SIZE * 4);
    for (let x = 0; x < SIZE; x++) {
      const totals = [0, 0, 0, 0];
      for (let dy = 0; dy < SCALE; dy++) {
        for (let dx = 0; dx < SCALE; dx++) {
          const index = ((y * SCALE + dy) * CANVAS + (x * SCALE + dx)) * 4;
          for (let channel = 0; channel < 4; channel++) totals[channel] += buffer[index + channel];
        }
      }
      for (let channel = 0; channel < 4; channel++) {
        row[x * 4 + channel] = Math.floor(totals[channel] / (SCALE * SCALE));
      }
    }
    rows.push(Buffer.concat([Buffer.from([0]), row]));
  }
  const header = Buffer.alloc(13);
  header.writeUInt32BE(SIZE, 0);
  header.writeUInt32BE(SIZE, 4);
  header[8] = 8;
  header[9] = 6;
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', header),
    chunk('IDAT', deflateSync(Buffer.concat(rows), { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

function vMark() {
  return [
    [258, 250],
    [380, 250],
    [512, 690],
    [644, 250],
    [766, 250],
    [590, 812],
    [434, 812],
  ].map(([x, y]) => [x * SCALE, y * SCALE]);
}

function buildIcon() {
  const buffer = blank();
  fillRoundedRect(buffer, 0, 0, CANVAS, CANVAS, 220 * SCALE, MIDNIGHT);
  strokeCircle(buffer, 512 * SCALE, 512 * SCALE, 356 * SCALE, 14 * SCALE, VIOLET, -2.55, 0.15);
  strokeCircle(buffer, 512 * SCALE, 512 * SCALE, 356 * SCALE, 14 * SCALE, AQUA, 0.45, 2.75);
  fillPolygon(buffer, vMark(), LIME);
  fillCircle(buffer, 512 * SCALE, 190 * SCALE, 38 * SCALE, ORANGE);
  return downsample(buffer);
}

function buildSplash() {
  const buffer = blank();
  strokeCircle(buffer, 512 * SCALE, 512 * SCALE, 366 * SCALE, 10 * SCALE, VIOLET, -2.55, 0.15);
  strokeCircle(buffer, 512 * SCALE, 512 * SCALE, 366 * SCALE, 10 * SCALE, AQUA, 0.45, 2.75);
  fillPolygon(buffer, vMark(), LIME);
  fillCircle(buffer, 512 * SCALE, 190 * SCALE, 32 * SCALE, ORANGE);
  return downsample(buffer);
}

mkdirSync(OUT_DIR, { recursive: true });
writeFileSync(join(OUT_DIR, 'velora_icon.png'), buildIcon());
writeFileSync(join(OUT_DIR, 'velora_splash.png'), buildSplash());
console.log(`Generated VELORA brand assets in ${OUT_DIR}`);
