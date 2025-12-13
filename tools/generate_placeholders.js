// Small script to generate placeholder PNG assets from base64 strings.
// Usage: node tools/generate_placeholders.js

const fs = require('fs');
const path = require('path');

const outDir = path.join(__dirname, '..', 'assets', 'images');
if (!fs.existsSync(outDir)) fs.mkdirSync(outDir, { recursive: true });

// 1x1 transparent PNG base64
const base64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=';

const files = ['shop.png', 'truck.png', 'delivery.png'];
for (const f of files) {
  const buf = Buffer.from(base64, 'base64');
  fs.writeFileSync(path.join(outDir, f), buf);
  console.log('Wrote', f);
}

console.log('Placeholder images generated in assets/images');
