# Cloth and leather • 26 December 2026

Both surface sets come from Poly Haven under its [CC0 asset license](https://polyhaven.com/license). The IDs, authors and physical coverage came from the [texture catalog](https://api.polyhaven.com/assets?t=textures). The [manifest](sources.json) records direct map URLs, byte counts and supplier MD5s. Every source was checked against the file metadata before conversion.

| Study | Credit | Scanned extent | Applied surfaces |
|---|---|---|---|
| [rough_linen](https://polyhaven.com/a/rough_linen) · [files](https://api.polyhaven.com/files/rough_linen) | colormass, photography and Rico Cilliers, processing | 271 × 271 mm | Flax tunic and dyed Woad cowl, hems and cloak |
| [brown_leather](https://polyhaven.com/a/brown_leather) · [files](https://api.polyhaven.com/files/brown_leather) | Rob Tuytel | 400 × 400 mm | Oxhide grip, straps, bracer, pouch and shoulder guard |

Run `python3 art/pathfinder/materials/prepare.py` and then import in Godot 4.8. Original 1K JPEGs are temporary. The two outfits at near and street distance share six 512² mipmapped maps. The [Godot adapter](../../../game/pathfinder/cloth/fabric.gd) uses color, OpenGL normal and packed red occlusion / green roughness. Leather and flax remain nonmetallic. Source UVs vary on trim, so fine details use an approximate physical scale. The Blender file retains the original design materials. The game applies the scans at runtime.
