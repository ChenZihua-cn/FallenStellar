// PNG in, glyph attributes out. No source pixels are stored in the movie.
// Run from the repo root with node scripts/engrave.cjs [campus library ...].
const fs = require('node:fs');
const zlib = require('node:zlib');
const { PNG } = require('pngjs');

const C = 216, R = 136, S = 5, W = C * S, H = R * S;
const clamp = (v, lo, hi) => Math.max(lo, Math.min(v, hi));

function blur(source, sigma) {
    const radius = Math.ceil(sigma * 2);
    const k = [];
    let sum = 0;
    for (let i = -radius; i <= radius; ++i) {
        const value = Math.exp(-i * i / (2 * sigma * sigma));
        sum += value;
        k.push(value);
    }
    const a = new Float32Array(W * H), b = new Float32Array(W * H);
    for (let i = 0; i < k.length; i++) k[i] /= sum;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        let s = 0;
        for (let i = -radius; i <= radius; ++i)
            s += k[i + radius] * source[y * W + clamp(x + i, 0, W - 1)];
        a[y * W + x] = s;
    }
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        let s = 0;
        for (let i = -radius; i <= radius; ++i)
            s += k[i + radius] * a[clamp(y + i, 0, H - 1) * W + x];
        b[y * W + x] = s;
    }
    return b;
}

function analyse(name) {
    const {width, height, data} = PNG.sync.read(fs.readFileSync('art-source/' + name + '.png'));
    const lum = new Float32Array(W * H), rgb = new Float32Array(C * R * 3);
    const scale = Math.min(width / W, height / H);
    const offsetX = (width - scale * W) * .5;
    const offsetY = (height - scale * H) * .5;
    for (let y = 0; y < H; ++y) for (let x = 0; x < W; ++x) {
        const p = (Math.floor(offsetY + y * scale) * width + Math.floor(offsetX + x * scale)) * 4;
        const cell = (Math.floor(y / S) * C + Math.floor(x / S)) * 3;
        for (let c = 0; c < 3; c++) rgb[cell + c] += data[p + c] / (S * S);
        lum[y * W + x] = data[p] * .28 + data[p + 1] * .59 + data[p + 2] * .13;
    }
    const fine = blur(lum, .85), coarse = blur(lum, 2.15);
    const band = fine.map((v, i) => v - coarse[i]);
    const out = Buffer.alloc(C * R * 2);
    let count = 0;
    for (let c = 0; c < C * R; ++c) {
        const a = rgb[3*c], b = rgb[3*c+1], d = rgb[3*c+2];
        const l = .28 * a + .59 * b + .13 * d;
        const tone = d > a * 1.2 ? (d > b * 1.25 ? 0 : 1)
            : b > a * 1.09 ? 2 : a < d * 1.14 ? 3
            : b < d * .96 ? 4 : b < a * .5 ? 5 : b < a * .76 ? 6 : 7;
        let level = clamp(Math.round((l - 9) / 7.6), 0, 31);
        // Sobel gradients are normals. Vote for the tangent, with unsigned angle.
        const votes = [0, 0, 0, 0];
        for (let v = 0; v < S; ++v) for (let u = 0; u < S; ++u) {
            const x = (c % C) * S + u, y = Math.floor(c / C) * S + v;
            if (!x || !y || x >= W-1 || y >= H-1) continue;
            const p = y*W+x;
            const e = band;
            const gx = e[p-W+1] + 2*e[p+1] + e[p+W+1] - e[p-W-1] - 2*e[p-1] - e[p+W-1];
            const gy = e[p+W-1] + 2*e[p+W] + e[p+W+1] - e[p-W-1] - 2*e[p-W] - e[p-W+1];
            const magnitude = Math.hypot(gx, gy);
            if (magnitude < 23) continue;
            const index = (Math.round(Math.atan2(gy, gx) * 4 / Math.PI) + 6) & 3;
            votes[index] += magnitude;
        }
        const best = Math.max(...votes);
        const dir = votes.indexOf(best);
        const strength = clamp(Math.round((best - 55) / 35), 0, 63);
        if (strength >= 6) count++;
        out[c*2] = tone * 32 + level;
        out[c*2+1] = strength * 4 + dir;
    }
    const packed = zlib.deflateSync(out, { level:9 });
    fs.writeFileSync('assets/ascii/' + name + '.bin', packed);
    console.log(name, width, height, count, 'edge cells,', packed.length, 'bytes');
}
fs.mkdirSync('assets/ascii', {recursive:true});
const targets = process.argv.slice(2);
for (const name of targets.length ? targets : ['campus','library','classroom','studio','emilia','lin']) analyse(name);
