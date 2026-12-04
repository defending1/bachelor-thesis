#import "@preview/cetz:0.5.2": canvas, draw

// Tensor color palette matching thesis styles
#let palette = (
  red: rgb("#E75151"),
  blue: rgb("#4F8FE0"),
  green: rgb("#65AC59"),
  purple: rgb("#8863A8"),
  orange: rgb("#F28D34"),
  grey: rgb("#A0A0A0"),
  brown: rgb("#A9795C"),
  pink: rgb("#F084B6"),
  teal: rgb("#16A085"),
)

// Letter voxel grids (height 7: y=0 to y=6)
#let letter-grid(char) = {
  if char == "G" {
    (" #### ",
     "#    #",
     "#     ",
     "#  ###",
     "#    #",
     " #### ",
     "      ")
  } else if char == "R" {
    ("##### ",
     "#    #",
     "##### ",
     "#   # ",
     "#    #",
     "#    #",
     "      ")
  } else if char == "A" {
    ("  ##  ",
     " #  # ",
     "#    #",
     "######",
     "#    #",
     "#    #",
     "      ")
  } else if char == "Z" {
    ("######",
     "    # ",
     "   #  ",
     "  #   ",
     " #    ",
     "######",
     "      ")
  } else if char == "I" {
    (" ### ",
     "  #  ",
     "  #  ",
     "  #  ",
     "  #  ",
     " ### ",
     "     ")
  } else if char == "E" {
    ("#####",
     "#    ",
     "#### ",
     "#    ",
     "#    ",
     "#####",
     "     ")
  } else if char == "È" {
    ("  #  ",
     "#####",
     "#    ",
     "#### ",
     "#    ",
     "#    ",
     "#####")
  } else if char == "P" {
    ("##### ",
     "#    #",
     "##### ",
     "#     ",
     "#     ",
     "#     ",
     "      ")
  } else if char == "L" {
    ("#    ",
     "#    ",
     "#    ",
     "#    ",
     "#    ",
     "#####",
     "     ")
  } else if char == "'" {
    ("##",
     "##",
     "  ",
     "  ",
     "  ",
     "  ",
     "  ")
  } else if char == "T" {
    ("#######",
     "   #   ",
     "   #   ",
     "   #   ",
     "   #   ",
     "   #   ",
     "       ")
  } else if char == "N" {
    ("#    #",
     "##   #",
     "# #  #",
     "#  # #",
     "#   ##",
     "#    #",
     "      ")
  } else if char == "O" {
    (" #### ",
     "#    #",
     "#    #",
     "#    #",
     "#    #",
     " #### ",
     "      ")
  } else if char == "C" {
    (" #### ",
     "#    #",
     "#     ",
     "#     ",
     "#    #",
     " #### ",
     "      ")
  } else if char == "S" {
    (" #### ",
     "#    #",
     " #### ",
     "     #",
     "#    #",
     " #### ",
     "      ")
  } else if char == "!" {
    (" ## ",
     " ## ",
     " ## ",
     " ## ",
     "    ",
     " ## ",
     "    ")
  } else {
    ("    ",
     "    ",
     "    ",
     "    ",
     "    ",
     "    ",
     "    ")
  }
}

// Projection math
#let iso-proj(x, y, z, scale: 0.18, angled: false) = {
  if angled {
    let px = (x - z * 0.75) * scale
    let py = (y + x * 0.35 + z * 0.45) * scale
    (px, py)
  } else {
    let px = (x + z * 0.5) * scale
    let py = (y + z * 0.5) * scale
    (px, py)
  }
}

// Draw a single 3D shaded voxel cube
#let draw-cube(x, y, z, base-color, scale: 0.18, angled: false) = {
  let p000 = iso-proj(x, y, z, scale: scale, angled: angled)
  let p100 = iso-proj(x+1, y, z, scale: scale, angled: angled)
  let p010 = iso-proj(x, y+1, z, scale: scale, angled: angled)
  let p110 = iso-proj(x+1, y+1, z, scale: scale, angled: angled)
  let p001 = iso-proj(x, y, z+1, scale: scale, angled: angled)
  let p101 = iso-proj(x+1, y, z+1, scale: scale, angled: angled)
  let p011 = iso-proj(x, y+1, z+1, scale: scale, angled: angled)
  let p111 = iso-proj(x+1, y+1, z+1, scale: scale, angled: angled)

  let top-color = base-color.lighten(30%)
  let front-color = base-color
  let side-color = base-color.darken(25%)

  let edge-stroke = 0.35pt + black.lighten(20%)

  if angled {
    // Top Face
    draw.line(p010, p110, p111, p011, close: true, fill: top-color, stroke: edge-stroke)
    // Front Face
    draw.line(p001, p101, p111, p011, close: true, fill: front-color, stroke: edge-stroke)
    // Right Side Face
    draw.line(p100, p101, p111, p110, close: true, fill: side-color, stroke: edge-stroke)
  } else {
    // Front Face
    draw.line(p000, p100, p110, p010, close: true, fill: front-color, stroke: edge-stroke)
    // Top Face
    draw.line(p010, p110, p111, p011, close: true, fill: top-color, stroke: edge-stroke)
    // Right Face
    draw.line(p100, p110, p111, p101, close: true, fill: side-color, stroke: edge-stroke)
  }
}

// Parse text into voxel coordinates
#let text-to-voxels(line-text, x-offset: 0, y-offset: 0, z-max: 1, letter-colors: ()) = {
  let voxels = ()
  let cursor-x = x-offset
  let color-idx = 0

  let palette-list = (
    palette.red, palette.orange, palette.green, palette.blue,
    palette.purple, palette.pink, palette.teal, palette.brown
  )

  for char in line-text.clusters() {
    if char == " " {
      cursor-x += 3
      continue
    }

    let grid = letter-grid(char)
    let char-width = grid.at(0).len()

    let char-color = if color-idx < letter-colors.len() {
      letter-colors.at(color-idx)
    } else {
      palette-list.at(calc.rem(color-idx, palette-list.len()))
    }
    color-idx += 1

    for row-idx in range(7) {
      let row = grid.at(row-idx)
      let y = y-offset + (6 - row-idx) // top row is y=6
      for col-idx in range(row.len()) {
        if row.slice(col-idx, col-idx+1) == "#" {
          let x = cursor-x + col-idx
          for z in range(z-max) {
            voxels.push((x: x, y: y, z: z, color: char-color))
          }
        }
      }
    }

    cursor-x += char-width + 1
  }

  voxels
}

// Compute line voxel width
#let line-width(line-text) = {
  let w = 0
  for char in line-text.clusters() {
    if char == " " {
      w += 3
    } else {
      let grid = letter-grid(char)
      w += grid.at(0).len() + 1
    }
  }
  if w > 0 { w - 1 } else { 0 }
}

// Sort voxels Painter's Algorithm
#let sort-voxels(voxels, angled: false) = {
  if angled {
    voxels.sorted(key: v => v.z * 100000 + v.y * 1000 + v.x)
  } else {
    voxels.sorted(key: v => v.z * 100000 + v.y * 1000 - v.x)
  }
}


// ======================================================
// DRAWING 1: Horizontal Frontal 3D Voxel "Per i tensori c'è speranza!"
// ======================================================
#let speranza-cetz-horizontal(scale: 0.14) = {
  canvas({
    let colors1 = (palette.red, palette.orange, palette.green, palette.blue, palette.purple, palette.pink, palette.teal, palette.brown, palette.red, palette.orange)
    let colors2 = (palette.teal, palette.purple, palette.red, palette.orange, palette.green, palette.blue, palette.purple, palette.pink, palette.brown, palette.teal, palette.blue, palette.purple, palette.red, palette.orange, palette.green)

    let w1 = line-width("PER I TENSORI")
    let w2 = line-width("C'È SPERANZA!")

    let offset-x1 = if w1 < w2 { calc.round((w2 - w1) / 2) } else { 0 }
    let offset-x2 = if w2 < w1 { calc.round((w1 - w2) / 2) } else { 0 }

    let vox1 = text-to-voxels("PER I TENSORI", x-offset: offset-x1, y-offset: 9, z-max: 2, letter-colors: colors1)
    let vox2 = text-to-voxels("C'È SPERANZA!", x-offset: offset-x2, y-offset: 0, z-max: 2, letter-colors: colors2)

    let all-voxels = sort-voxels(vox1 + vox2, angled: false)

    for v in all-voxels {
      draw-cube(v.x, v.y, v.z, v.color, scale: scale, angled: false)
    }
  })
}


// ======================================================
// DRAWING 2: Angled Isometric 3D Voxel "Per i tensori c'è speranza!"
// ======================================================
#let speranza-cetz-angled(scale: 0.14) = {
  canvas({
    let colors1 = (palette.red, palette.orange, palette.green, palette.blue, palette.purple, palette.pink, palette.teal, palette.brown, palette.red, palette.orange)
    let colors2 = (palette.teal, palette.purple, palette.red, palette.orange, palette.green, palette.blue, palette.purple, palette.pink, palette.brown, palette.teal, palette.blue, palette.purple, palette.red, palette.orange, palette.green)

    let w1 = line-width("PER I TENSORI")
    let w2 = line-width("C'È SPERANZA!")

    let offset-x1 = if w1 < w2 { calc.round((w2 - w1) / 2) } else { 0 }
    let offset-x2 = if w2 < w1 { calc.round((w1 - w2) / 2) } else { 0 }

    let vox1 = text-to-voxels("PER I TENSORI", x-offset: offset-x1, y-offset: 9, z-max: 1, letter-colors: colors1)
    let vox2 = text-to-voxels("C'È SPERANZA!", x-offset: offset-x2, y-offset: 0, z-max: 1, letter-colors: colors2)

    let all-voxels = sort-voxels(vox1 + vox2, angled: true)

    for v in all-voxels {
      draw-cube(v.x, v.y, v.z, v.color, scale: scale, angled: true)
    }
  })
}
