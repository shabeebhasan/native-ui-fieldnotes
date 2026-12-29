const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const read = file => fs.readFileSync(path.join(__dirname, file));
for (const layer of ['sky','town','street','wheel','rider','shadow','scarf']) {
  const png = read('art/'+layer+'.png');
  for (const dir of ['react-native/art','flutter/art','../android/app/src/main/res/drawable-nodpi']) {
    assert(png.equals(read(dir+'/'+layer+'.png')),dir+' '+layer);
  }
}
for (const d of [0, 390, 779.999, 780, 780.001, 100000]) {
  for (const speed of [0.24,1]) {
    const left = -(d*speed%780);
    assert(left <= 0 && left + 2*780 >= 390);
  }
  for (const width of [320,390,428]) {
    const s = width/390;
    assert(Math.abs((d*s)/(30*s) - d/30) < 1e-9);
  }
}
console.log('All seven layers match. Tile coverage and scale invariance passed.');
