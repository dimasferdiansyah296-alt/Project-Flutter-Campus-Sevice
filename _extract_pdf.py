import pdfplumber
import sys

src = r"C:\Users\user\Downloads\Dokumen_Perancangan_Campus_Service.pdf"
out = r"c:\flutter\campus service\_pdf_text.txt"

with pdfplumber.open(src) as pdf:
    with open(out, "w", encoding="utf-8") as f:
        f.write(f"TOTAL PAGES: {len(pdf.pages)}\n\n")
        for i, page in enumerate(pdf.pages):
            f.write(f"\n===== PAGE {i+1} =====\n")
            text = page.extract_text() or ""
            f.write(text)
            f.write("\n")
print("done")
