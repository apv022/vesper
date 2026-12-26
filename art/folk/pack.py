"""Share identical embedded Blender images between the five folk exports."""
from pathlib import Path
import json
import struct

root = Path("game/folk")
models = ("Bram", "Isla", "Sela", "Tavi", "Watch")
sources = {"Twill": "Bram_Twill", "Mottle": "Bram_Mottle",
           "Sun": "Bram_Salt and sun", "Salt": "Sela_Salt and sun"}


def align(block, pad=b"\0"):
    return block + pad * (-len(block) % 4)


def share(path, files):
    glb = path.read_bytes()
    magic, version, size, length, kind = struct.unpack_from("<4sIII4s", glb)
    assert (magic, version, size, kind) == (b"glTF", 2, len(glb), b"JSON")
    doc = json.loads(glb[20:20+length])
    binary = glb[28+length:]
    assert len(doc["buffers"]) == 1

    def payload(view):
        start = view.get("byteOffset", 0)
        return binary[start:start+view["byteLength"]]

    removed = set()
    for image in doc["images"]:
        if "uri" in image:
            assert image["uri"] in files.values()
            continue
        index = image.pop("bufferView")
        removed.add(index)
        image["uri"] = files[payload(doc["bufferViews"][index])]
    if not removed:
        return glb
    offsets = {}
    output = bytearray()
    views = []
    for i, view in enumerate(doc["bufferViews"]):
        if i in removed:
            continue
        offsets[i] = len(views)
        data = payload(view)
        view["byteOffset"] = len(output)
        output.extend(align(data))
        views.append(view)
    doc["bufferViews"] = views
    doc["buffers"][0]["byteLength"] = len(output)

    def remap(obj):
        if isinstance(obj, dict):
            if "bufferView" in obj:
                obj["bufferView"] = offsets[obj["bufferView"]]
            for item in obj.values():
                remap(item)
        elif isinstance(obj, list):
            for item in obj:
                remap(item)

    remap(doc)
    meta = align(json.dumps(doc, separators=(",", ":")).encode(), b" ")
    return (struct.pack("<4sIII4s", magic, version, 28+len(meta)+len(output),
                        len(meta), kind) + meta + struct.pack("<I4s", len(output),
                                                              b"BIN\0") + output)


if __name__ == "__main__":
    files = {(root / (name + ".png")).read_bytes(): name + ".png" for name in sources}
    packed = {p: share(p, files) for p in (root / (m+".glb") for m in models)}
    for path, blob in packed.items():
        if path.read_bytes() != blob:
            path.write_bytes(blob)
