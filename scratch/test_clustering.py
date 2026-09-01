import os, sys
from PIL import Image
import numpy as np
from scipy.ndimage import binary_dilation, label, find_objects

sys.stdout.reconfigure(encoding='utf-8')

def analyze_sheet_clusters(img_path, dilation=12):
    im = Image.open(img_path).convert('RGBA')
    arr = np.array(im)
    alpha = arr[:, :, 3]
    
    # Visible mask
    mask = alpha > 25
    struct = np.ones((dilation, dilation))
    dilated = binary_dilation(mask, structure=struct)
    
    labeled, num_features = label(dilated)
    slices = find_objects(labeled)
    
    boxes = []
    for i, sl in enumerate(slices):
        if sl is None: continue
        ymin, ymax = sl[0].start, sl[0].stop
        xmin, xmax = sl[1].start, sl[1].stop
        
        sub_alpha = alpha[ymin:ymax, xmin:xmax]
        nz_y, nz_x = np.nonzero(sub_alpha > 25)
        if len(nz_y) == 0: continue
        
        act_ymin = ymin + nz_y.min()
        act_ymax = ymin + nz_y.max() + 1
        act_xmin = xmin + nz_x.min()
        act_xmax = xmin + nz_x.max() + 1
        
        w = act_xmax - act_xmin
        h = act_ymax - act_ymin
        if w < 20 or h < 20: continue
        
        crop = im.crop((act_xmin, act_ymin, act_xmax, act_ymax))
        
        # calculate mean color
        crop_arr = np.array(crop)
        c_m = crop_arr[:,:,3] > 30
        mean_rgb = crop_arr[:,:,:3][c_m].mean(axis=0).astype(int) if np.any(c_m) else [0,0,0]
        
        boxes.append({
            'box': (act_xmin, act_ymin, act_xmax, act_ymax),
            'w': w,
            'h': h,
            'aspect': w / h,
            'rgb': list(mean_rgb),
            'crop': crop
        })
        
    print(f"\n=======================================================")
    print(f"Sheet: {img_path} | Dilation: {dilation} | Items: {len(boxes)}")
    print(f"=======================================================")
    
    # Sort top-to-bottom, left-to-right
    boxes.sort(key=lambda b: (b['box'][1] // 80, b['box'][0]))
    
    out_dir = f"scratch/clean_sliced_{os.path.basename(img_path)[:7]}"
    os.makedirs(out_dir, exist_ok=True)
    
    for idx, b in enumerate(boxes):
        xmin, ymin, xmax, ymax = b['box']
        save_path = f"{out_dir}/item_{idx:02d}_{b['w']}x{b['h']}_rgb_{b['rgb'][0]}_{b['rgb'][1]}_{b['rgb'][2]}.png"
        b['crop'].save(save_path)
        print(f"[{idx:02d}] Pos:({xmin:4d},{ymin:4d}) Size:{b['w']:4d}x{b['h']:<4d} Aspect:{b['aspect']:4.2f} RGB:{b['rgb']} -> {save_path}")

if __name__ == '__main__':
    for d in [10, 14, 18]:
        print(f"\n--- TESTING DILATION {d} ---")
        analyze_sheet_clusters('temp/واجهة/ChatGPT Image 1 سبتمبر 2026، 07_50_35 م.png', dilation=d)
