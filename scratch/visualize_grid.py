import os, sys
from PIL import Image
import numpy as np

sys.stdout.reconfigure(encoding='utf-8')

# Let's inspect the two sheets in 2D grid/projection to see where the actual objects are situated
for sheet_name in ['temp/واجهة/ChatGPT Image 1 سبتمبر 2026، 07_50_35 م.png', 'temp/واجهة/ل.png']:
    im = Image.open(sheet_name).convert('RGBA')
    arr = np.array(im)
    alpha = arr[:,:,3]
    w, h = im.size
    print(f"\n==================== {sheet_name} ({w}x{h}) ====================")
    
    # 16x16 block alpha density map to visualize the layout
    block_h, block_w = 32, 32
    rows = h // block_h
    cols = w // block_w
    grid = np.zeros((rows, cols), dtype=int)
    for r in range(rows):
        for c in range(cols):
            block = alpha[r*block_h:(r+1)*block_h, c*block_w:(c+1)*block_w]
            grid[r, c] = 1 if (block > 30).mean() > 0.05 else 0
            
    # Print ASCII layout map
    for r in range(rows):
        row_str = "".join(["#" if grid[r, c] else "." for c in range(cols)])
        print(f"y={r*block_h:4d}: {row_str}")
