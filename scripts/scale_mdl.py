"""
scale_mdl.py

For each .mdl file in the script's directory, produces scaled variants at
90%, 80%, 70%, 60%, and 50% into an "output" subdirectory.

Output naming: <stem>_<percent>.mdl  (e.g. soldier_50.mdl)

Quake MDL vertex coords are stored as compressed bytes decoded at runtime via:
    real = byte * header.scale[i] + header.origin[i]
So scaling only requires adjusting a few floats in the header — no vertex data changes.
"""

import struct
from pathlib import Path

SCALES = [90, 80, 70, 60, 50]

# MDL header field offsets (all little-endian)
#   0  magic            char[4]  "IDPO"
#   4  version          int32    6
#   8  scale            float[3]
#  20  origin           float[3]
#  32  boundingradius   float
#  36  eyeposition      float[3]
#  80  size             float    (average triangle size)

FLOAT3_OFFSETS = [8, 20, 36]   # scale, origin, eyeposition
FLOAT1_OFFSETS = [32, 80]      # boundingradius, size


def scale_mdl(data: bytes, factor: float) -> bytes:
    if data[0:4] != b'IDPO':
        raise ValueError("missing IDPO magic")
    if struct.unpack_from('<i', data, 4)[0] != 6:
        raise ValueError("unsupported MDL version (expected 6)")

    result = bytearray(data)

    for base in FLOAT3_OFFSETS:
        for i in range(3):
            off = base + i * 4
            val = struct.unpack_from('<f', data, off)[0]
            struct.pack_into('<f', result, off, val * factor)

    for off in FLOAT1_OFFSETS:
        val = struct.unpack_from('<f', data, off)[0]
        struct.pack_into('<f', result, off, val * factor)

    return bytes(result)


def main():
    script_dir = Path(__file__).parent
    output_dir = script_dir / "output"
    output_dir.mkdir(exist_ok=True)

    mdl_files = sorted(script_dir.glob("*.mdl"))
    if not mdl_files:
        print("No .mdl files found alongside the script.")
        return

    for mdl_path in mdl_files:
        print(f"{mdl_path.name}")
        try:
            data = mdl_path.read_bytes()
            for pct in SCALES:
                scaled = scale_mdl(data, pct / 100.0)
                out_path = output_dir / f"{mdl_path.stem}_{pct}.mdl"
                out_path.write_bytes(scaled)
                print(f"  -> {out_path.name}")
        except (ValueError, struct.error) as e:
            print(f"  SKIPPED: {e}")


if __name__ == "__main__":
    main()
