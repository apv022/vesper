#!/bin/sh
# Run from the repository root with curl, unzip, coreutils and ImageMagick 6.
set -eu
out="$PWD/game/rose"
work="$(mktemp -d)"
cd "$work"
base=https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/sandstone_blocks_05
for map in diff nor_gl rough; do
 file="sandstone_blocks_05_${map}_1k.jpg"
 curl -fsSL "$base/$file" -o "$file"
done
curl -fsSL 'https://ambientcg.com/get?file=Plaster007_1K-JPG.zip' -o Plaster007.zip
sha256sum -c - <<'CHECK'
75c7d96a8e60c4c5073767508e34e88c73677a3641e40bb8aaa0f1d6674391c0  Plaster007.zip
d17c322d9e793ab9fc198948a34f2632595560471ff8714f2b0e052bc75c9ee3  sandstone_blocks_05_diff_1k.jpg
ab42361855310d8de9b11470c6b21e512c9926decd5548dc9e9d72bd6cc06f3e  sandstone_blocks_05_nor_gl_1k.jpg
4f4d27fc3186e18db5423ddbd41902cd5c5bd5642d4cdea89610c1b5d1f9821d  sandstone_blocks_05_rough_1k.jpg
CHECK
unzip -q Plaster007.zip '*_Color.jpg' '*_NormalGL.jpg' '*_Roughness.jpg'
pack_surface(){
 convert "$2" -resize "$5" -strip -sampling-factor 4:4:4 -quality 91 "$out/$1.jpg"
 # OpenGL tangent X/Y in RG, linear roughness in B. Never chroma-subsample data.
 convert \( "$3" -channel RG -separate +channel \) "$4" -set colorspace sRGB -combine \
  -resize 512x512 -strip -sampling-factor 4:4:4 -quality 96 "$out/${1}_nr.jpg"
}
pack_surface ashlar sandstone_blocks_05_diff_1k.jpg sandstone_blocks_05_nor_gl_1k.jpg sandstone_blocks_05_rough_1k.jpg 768x768
pack_surface lime Plaster007_1K-JPG_Color.jpg Plaster007_1K-JPG_NormalGL.jpg Plaster007_1K-JPG_Roughness.jpg 512x512
echo "Source inputs remain in $work"
