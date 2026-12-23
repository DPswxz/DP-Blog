const { createCanvas, loadImage } = require('@napi-rs/canvas')
const fs = require('node:fs')
const path = require('node:path')
const assets = path.resolve(__dirname, '../docs/public/blog-assets')
const source = fs.readFileSync(path.join(assets, 'favicon.svg'), 'utf8')

async function render(size, square = false) {
  const svg = source.replace('width="64" height="64"', `width="${size*4}" height="${size*4}"`)
  const image = await loadImage(Buffer.from(svg))
  const canvas = createCanvas(size, size)
  const ctx = canvas.getContext('2d')
  if (square) {
    ctx.fillStyle = '#252248'
    ctx.fillRect(0, 0, size, size)
  }
  ctx.imageSmoothingQuality = 'high'
  ctx.drawImage(image, 0, 0, size, size)
  return canvas.toBuffer('image/png')
}

async function build() {
  for (const [size, name] of [[16,'favicon-16'],[32,'favicon-32'],[180,'apple-touch-icon'],[192,'icon-192'],[512,'icon-512']]) {
    fs.writeFileSync(path.join(assets, name + '.png'), await render(size, size === 180))
  }
  const sizes = [16,32,48]
  const header = Buffer.alloc(6 + sizes.length * 16)
  header.writeUInt16LE(1, 2)
  header.writeUInt16LE(sizes.length, 4)
  const images = []
  let offset = header.length
  for (const size of sizes) {
    const png = await render(size)
    const pos = 6 + 16 * images.length
    header[pos] = header[pos+1] = size
    header.writeUInt16LE(1, pos+4)
    header.writeUInt16LE(32, pos+6)
    header.writeUInt32LE(png.length, pos+8)
    header.writeUInt32LE(offset, pos+12)
    images.push(png)
    offset += png.length
  }
  fs.writeFileSync(path.join(assets, 'favicon.ico'), Buffer.concat([header, ...images]))
}
build().catch(error => {console.error(error); process.exitCode = 1})
