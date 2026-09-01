import os, glob
from PIL import Image
import numpy as np

def classify_items():
    items = []
    for sheet, sdir in [('sheet1', 'scratch/extracted_sheet1'), ('sheet2', 'scratch/extracted_sheet2')]:
        for f in glob.glob(f'{sdir}/*.png'):
            im = Image.open(f)
            w, h = im.size
            arr = np.array(im)
            alpha = arr[:,:,3]
            rgb = arr[:,:,:3]
            mask = alpha > 40
            mean_rgb = rgb[mask].mean(axis=0).astype(int) if np.any(mask) else [0,0,0]
            items.append({
                'file': f,
                'sheet': sheet,
                'name': os.path.basename(f),
                'w': w,
                'h': h,
                'ratio': w / h,
                'area': w * h,
                'rgb': mean_rgb
            })
            
    items.sort(key=lambda x: x['area'], reverse=True)
    for it in items:
        r, g, b = it['rgb']
        color_tag = 'neutral'
        if r > 180 and g > 150 and b < 100: color_tag = 'gold/yellow'
        elif g > 150 and r < 140 and b < 140: color_tag = 'green'
        elif b > 180 and r < 120 and g < 180: color_tag = 'blue'
        elif r > 100 and b > 160: color_tag = 'purple'
        elif r > 180 and g < 120 and b < 120: color_tag = 'red'
        elif r > 180 and g > 80 and b < 80: color_tag = 'orange'
        elif r > 180 and g < 120 and b > 120: color_tag = 'pink'
        
        name_str = it['name']
        print(f"{it['sheet']} | {name_str:<45} | {it['w']:4d}x{it['h']:<4d} | {it['ratio']:4.2f} | {color_tag:<12} | RGB:{list(it['rgb'])}")

if __name__ == '__main__':
    classify_items()
