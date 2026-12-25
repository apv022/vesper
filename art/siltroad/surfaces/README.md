# Silt Road surface workshop

All imagery in `game/siltroad/surfaces` is original to Vesper. The woven seal, glazed pottery, solar inlay and other motifs are fictional. No scans, photographs, fonts or external art assets are used. The generator and its outputs follow Vesper’s [GNU AGPL v3.0](../../../LICENSE).

To rebuild from the repository root run `python3 art/siltroad/surfaces/loom.py`. The deterministic generator uses NumPy, SciPy and Pillow, tested with versions 2.3.5, 1.17.0 and 13.0.0 respectively. It overwrites different PNGs, so preserve manual changes first.

## Material guide

Each key is a 512 × 512 sRGB albedo PNG with a matching **_n.png** OpenGL tangent-space normal. Use linear normal sampling, mipmaps and no green-channel inversion. Each texture occupies its own full UV square. V increases from top to bottom. Set repeat on curved surfaces. These are opaque tiles. Use silhouette geometry for physical fringes and bevels.

| Key | Intended application | UV guidance |
| --- | --- | --- |
| indigo | Seal-house standard, cargo drape | One whole motif per hanging panel |
| stripe | Sun-faded market awning | Tile across U, V=1 at the tasseled hem |
| ceramic | Wheel-thrown amphora or bowl | Wrap U, shoulder glaze at V=.30 |
| stamp | Oxidized twin-ring trade seal | One square on the end of the die, center at .5/.5 |
| sun | Turquoise glass and worn gold rays | One square per sun disc |
| brass | Oxidized hardware | Continuous on both axes |
| papyrus | Reed paper or dry matting | Longest strips vertical |
| wood | Rope hoist, beams and wheel rims | V follows the timber grain |
| limestone | Calcite-veined warm stone | Bedding horizontal |

All eighteen PNGs total about 6.8 MiB on disk. An uncompressed worst-case estimate at four bytes per texel with full mips is 24 MiB for the set. Reuse resources between locations. Normal maps, especially on distant props, can be omitted on low detail.
