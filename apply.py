#!/usr/bin/env python3
"""Usage: python3 apply.py "your original.tzx" smooth.tzx   (applies manic-miner-smooth.ips)"""
import hashlib, os, sys
ORIGINAL, SMOOTH = "c36e401394dba6d827589badcf94007f44d8a874bd654e5940fc040462e008d8", "bf5b1e615792ab4a423cb042ad34e358cacfe60af41d7ebe0087a3198ecab9fc"
def patch(data, ips):
    if ips[:5] != b"PATCH": sys.exit("The patch file is damaged.")
    out, i = bytearray(data), 5
    while ips[i:i + 3] != b"EOF":
        at, n = int.from_bytes(ips[i:i + 3], "big"), int.from_bytes(ips[i + 3:i + 5], "big")
        out[at:at + n] = ips[i + 5:i + 5 + n]; i += 5 + n
    return bytes(out)
if __name__ == "__main__":
    if len(sys.argv) != 3: sys.exit(__doc__)
    if os.path.exists(sys.argv[2]): sys.exit("That output file already exists. Choose another name.")
    data = open(sys.argv[1], "rb").read()
    if hashlib.sha256(data).hexdigest() != ORIGINAL: sys.exit("This is not the tape the patch was made for (Software Projects release, 33299 bytes).")
    out = patch(data, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "manic-miner-smooth.ips"), "rb").read())
    if hashlib.sha256(out).hexdigest() != SMOOTH: sys.exit("Something went wrong; nothing was saved.")
    open(sys.argv[2], "wb").write(out); print("Done:", sys.argv[2])
