import zlib
import struct
import os


def write_png(path, w, h, base_rgb):
    raw = bytearray()
    for y in range(h):
        raw.append(0)  # filter type 0
        for x in range(w):
            # pola sederhana: gradien + garis diagonal
            shade = (x + y) // 12
            r = (base_rgb[0] + shade) % 256
            g = (base_rgb[1] + shade // 2) % 256
            b = (base_rgb[2] + shade // 3) % 256
            if (x // 40 + y // 40) % 2 == 0:
                r = min(255, r + 25)
                g = min(255, g + 25)
                b = min(255, b + 25)
            raw += bytes([r, g, b])

    def chunk(typ, data):
        out = struct.pack('>I', len(data)) + typ + data
        out += struct.pack('>I', zlib.crc32(typ + data) & 0xFFFFFFFF)
        return out

    sig = b'\x89PNG\r\n\x1a\n'
    ihdr = struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)
    idat = zlib.compress(bytes(raw), 9)
    with open(path, 'wb') as f:
        f.write(sig + chunk(b'IHDR', ihdr) + chunk(b'IDAT', idat) + chunk(b'IEND', b''))


base = r"c:\flutter\campus service\campus_service_api\storage\app\public\foto_laporan"
os.makedirs(base, exist_ok=True)
write_png(os.path.join(base, 'contoh-1.png'), 600, 400, (60, 90, 160))
write_png(os.path.join(base, 'contoh-2.png'), 600, 400, (165, 75, 75))
write_png(os.path.join(base, 'contoh-3.png'), 600, 400, (70, 140, 95))
print("gambar contoh dibuat")
