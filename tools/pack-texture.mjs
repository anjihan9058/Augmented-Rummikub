import { readFileSync, writeFileSync } from 'node:fs';
import { zstdCompressSync, constants } from 'node:zlib';

const [source, size, output] = process.argv.slice(2);
const rgba = readFileSync(source);
for (let i = 0; i < rgba.length; i += 4) {
  const b = rgba[i];
  rgba[i] = rgba[i + 2];
  rgba[i + 2] = b;
}
const compressed = zstdCompressSync(rgba, {
  params: { [constants.ZSTD_c_compressionLevel]: 15 },
});
const parts = compressed.toString('base64').match(/.{1,96000}/g);
const model = {
  ClassName: 'IntValue',
  Properties: { Value: Number(size) },
  Children: parts.map((Value, i) => ({
    ClassName: 'StringValue',
    Name: String(i + 1),
    Properties: { Value },
  })),
};
writeFileSync(output, JSON.stringify(model) + '\n');
