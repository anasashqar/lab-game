import os, shutil
from PIL import Image
import numpy as np

# Prepare destination directories
base_ui = "assets/ui"
dirs = {
    "bg": f"{base_ui}/backgrounds",
    "buttons": f"{base_ui}/buttons",
    "cards": f"{base_ui}/cards",
    "icons": f"{base_ui}/icons",
    "frames": f"{base_ui}/frames",
    "badges": f"{base_ui}/badges"
}

for d in dirs.values():
    os.makedirs(d, exist_ok=True)

# 1. Process Background
bg_src = "temp/واجهة/خلفية .png"
if os.path.exists(bg_src):
    im_bg = Image.open(bg_src)
    # Save optimized background
    im_bg.save(f"{dirs['bg']}/main_background.png", quality=95)
    print("Saved main_background.png (1536x1024)")

# Helper to categorize and copy assets cleanly
def process_and_export():
    exported = []
    
    # Large Banner / Frames
    shutil.copy("scratch/extracted_sheet1/item_03_910x392_rgb_177_159_133.png", f"{dirs['frames']}/header_banner_frame.png")
    shutil.copy("scratch/extracted_sheet1/item_09_690x595_rgb_143_127_112.png", f"{dirs['frames']}/dialog_window_frame.png")
    shutil.copy("scratch/extracted_sheet1/item_24_491x412_rgb_139_65_209.png", f"{dirs['frames']}/panel_container_purple.png")
    
    # Large Action Buttons
    shutil.copy("scratch/extracted_sheet2/item_22_514x161_rgb_106_197_22.png", f"{dirs['buttons']}/btn_play_large_green.png")
    shutil.copy("scratch/extracted_sheet1/item_08_612x180_rgb_118_50_203.png", f"{dirs['buttons']}/btn_action_large_purple.png")
    
    # Experiment Cards (Frames/Backgrounds for the 6 experiments)
    shutil.copy("scratch/extracted_sheet2/item_10_248x185_rgb_95_164_227.png", f"{dirs['cards']}/card_bg_blue.png")
    shutil.copy("scratch/extracted_sheet2/item_08_257x179_rgb_127_144_166.png", f"{dirs['cards']}/card_bg_slate.png")
    shutil.copy("scratch/extracted_sheet2/item_07_259x188_rgb_197_119_137.png", f"{dirs['cards']}/card_bg_pink.png")
    shutil.copy("scratch/extracted_sheet2/item_05_212x205_rgb_130_167_125.png", f"{dirs['cards']}/card_bg_green.png")
    shutil.copy("scratch/extracted_sheet2/item_00_241x232_rgb_182_144_70.png", f"{dirs['cards']}/card_bg_gold.png")
    shutil.copy("scratch/extracted_sheet1/item_05_208x207_rgb_154_98_214.png", f"{dirs['cards']}/card_bg_purple.png")
    shutil.copy("scratch/extracted_sheet1/item_04_207x207_rgb_229_165_48.png", f"{dirs['cards']}/card_bg_amber.png")
    
    # Experiment Icons
    shutil.copy("scratch/extracted_sheet2/item_24_193x147_rgb_26_164_239.png", f"{dirs['icons']}/exp_optics_prism.png")
    shutil.copy("scratch/extracted_sheet2/item_23_188x148_rgb_235_63_139.png", f"{dirs['icons']}/exp_magnetism.png")
    shutil.copy("scratch/extracted_sheet2/item_27_169x165_rgb_241_189_27.png", f"{dirs['icons']}/exp_chemistry_flask.png")
    shutil.copy("scratch/extracted_sheet2/item_26_166x175_rgb_215_88_86.png", f"{dirs['icons']}/exp_microscope_biology.png")
    shutil.copy("scratch/extracted_sheet2/item_25_144x201_rgb_91_186_231.png", f"{dirs['icons']}/exp_pendulum_physics.png")
    shutil.copy("scratch/extracted_sheet2/item_03_155x188_rgb_61_155_214.png", f"{dirs['icons']}/exp_circuits_electricity.png")
    shutil.copy("scratch/extracted_sheet1/item_12_130x185_rgb_85_167_223.png", f"{dirs['icons']}/exp_astronomy_telescope.png")
    shutil.copy("scratch/extracted_sheet1/item_33_147x174_rgb_210_199_138.png", f"{dirs['icons']}/exp_solar_system.png")
    
    # UI Control Buttons and Badges
    shutil.copy("scratch/extracted_sheet1/item_27_91x94_rgb_39_182_219.png", f"{dirs['buttons']}/btn_circle_cyan.png")
    shutil.copy("scratch/extracted_sheet1/item_10_90x89_rgb_63_196_58.png", f"{dirs['buttons']}/btn_circle_green.png")
    shutil.copy("scratch/extracted_sheet1/item_28_87x81_rgb_239_178_27.png", f"{dirs['buttons']}/btn_circle_gold.png")
    shutil.copy("scratch/extracted_sheet1/item_32_83x83_rgb_196_194_229.png", f"{dirs['buttons']}/btn_circle_purple.png")
    shutil.copy("scratch/extracted_sheet2/item_20_75x74_rgb_210_208_226.png", f"{dirs['buttons']}/btn_circle_silver.png")
    
    # Stars & Rewards
    shutil.copy("scratch/extracted_sheet1/item_29_57x56_rgb_237_170_23.png", f"{dirs['badges']}/star_gold_large.png")
    shutil.copy("scratch/extracted_sheet2/item_01_51x72_rgb_244_189_27.png", f"{dirs['badges']}/trophy_gold.png")
    shutil.copy("scratch/extracted_sheet1/item_07_41x38_rgb_234_154_17.png", f"{dirs['badges']}/star_gold_medium.png")
    shutil.copy("scratch/extracted_sheet1/item_35_32x32_rgb_235_163_25.png", f"{dirs['badges']}/star_gold_small.png")
    shutil.copy("scratch/extracted_sheet2/item_04_34x46_rgb_248_194_26.png", f"{dirs['badges']}/medal_gold.png")
    
    # Functional icons (Close, Settings, Sound, Back, Checkmark, Lock)
    shutil.copy("scratch/extracted_sheet1/item_11_33x46_rgb_228_88_37.png", f"{dirs['icons']}/icon_close_red.png")
    shutil.copy("scratch/extracted_sheet1/item_02_33x25_rgb_228_87_45.png", f"{dirs['icons']}/icon_cross.png")
    shutil.copy("scratch/extracted_sheet1/item_06_57x69_rgb_21_143_229.png", f"{dirs['icons']}/icon_settings_gear.png")
    shutil.copy("scratch/extracted_sheet1/item_36_78x50_rgb_20_130_225.png", f"{dirs['icons']}/icon_log_book.png")
    shutil.copy("scratch/extracted_sheet1/item_34_52x61_rgb_13_128_228.png", f"{dirs['icons']}/icon_sound_on.png")
    shutil.copy("scratch/extracted_sheet1/item_14_50x35_rgb_17_135_224.png", f"{dirs['icons']}/icon_music_note.png")
    shutil.copy("scratch/extracted_sheet1/item_22_67x66_rgb_64_199_66.png", f"{dirs['icons']}/icon_check_green.png")
    shutil.copy("scratch/extracted_sheet1/item_20_57x57_rgb_81_201_62.png", f"{dirs['icons']}/icon_play_green.png")
    shutil.copy("scratch/extracted_sheet1/item_15_55x53_rgb_77_197_57.png", f"{dirs['icons']}/icon_arrow_right.png")
    shutil.copy("scratch/extracted_sheet1/item_19_56x56_rgb_65_197_63.png", f"{dirs['icons']}/icon_arrow_left.png")

process_and_export()
print("All assets organized and exported successfully into assets/ui/")
