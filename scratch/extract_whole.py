import os, sys
from PIL import Image
import numpy as np
from scipy.ndimage import binary_dilation, label, find_objects

sys.stdout.reconfigure(encoding='utf-8')

def find_whole_items(img_path, dilation_radius=25, min_area=1000):
    im = Image.open(img_path).convert('RGBA')
    arr = np.array(im)
    alpha = arr[:,:,3]
    
    # Binary mask of visible pixels
    mask = alpha > 15
    
    # Dilate by dilation_radius to group sparks, bubbles, and text with their respective icons/panels
    struct = np.ones((dilation_radius, dilation_radius))
    dilated = binary_dilation(mask, structure=struct)
    
    labeled, num_features = label(dilated)
    slices = find_objects(labeled)
    
    print(f"=== {img_path} (Dilation {dilation_radius}) ===")
    print(f"Found {num_features} grouped regions")
    
    boxes = []
    for i, sl in enumerate(slices):
        if sl is None: continue
        ymin, ymax = sl[0].start, sl[0].stop
        xmin, xmax = sl[1].start, sl[1].stop
        
        # Now find the EXACT tight bounding box of visible pixels (alpha > 15) inside this region
        sub_alpha = alpha[ymin:ymax, xmin:xmax]
        nz_y, nz_x = np.nonzero(sub_alpha > 15)
        if len(nz_y) == 0: continue
        
        actual_ymin = ymin + nz_y.min()
        actual_ymax = ymin + nz_y.max() + 1
        actual_xmin = xmin + nz_x.min()
        actual_xmax = xmin + nz_x.max() + 1
        
        w = actual_xmax - actual_xmin
        h = actual_ymax - actual_ymin
        area = w * h
        if area < min_area: continue
        
        boxes.append({
            'id': i,
            'box': (actual_xmin, actual_ymin, actual_xmax, actual_ymax),
            'w': w,
            'h': h,
            'area': area
        })
        
    boxes.sort(key=lambda b: (b['box'][1] // 100, b['box'][0])) # sort row by row
    
    os.makedirs(f"scratch/whole_items_{os.path.basename(img_path)[:6]}", exist_ok=True)
    for idx, b in enumerate(boxes):
        xmin, ymin, xmax, ymax = b['box']
        crop = im.crop((xmin, ymin, xmax, ymax))
        out_name = f"scratch/whole_items_{os.path.basename(img_path)[:6]}/item_{idx:02d}_{b['w']}x{b['h']}_at_{xmin}_{ymin}.png"
        crop.save(out_name)
        print(f"  Item {idx:02d}: Box ({xmin:4d}, {ymin:4d}, {xmax:4d}, {ymax:4d}) | Size: {b['w']:4d}x{b['h']:<4d} | Aspect: {b['w']/b['h']:4.2f} -> {out_name}")

if __name__ == '__main__':
    find_whole_items('temp/واجهة/ChatGPT Image 1 سبتمبر 2026، 07_50_35 م.png', dilation_radius=40, min_area=1500)
    find_whole_items('temp/واجهة/ل.png', dilation_radius=30, min_area=1500)
