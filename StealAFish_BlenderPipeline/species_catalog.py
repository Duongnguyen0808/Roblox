"""
species_catalog.py
Central catalog of all 27 sea creatures for Steal a Fish (Blender bpy procedural pipeline).
"""

SPECIES_CATALOG = [
    # Common
    {"id": "ca_com", "name": "Ca Com", "rarity": "Common", "profile": "SmallFish", "scale": 0.85, "length": 2.4, "width": 0.55, "height": 0.65, "color": (0.65, 0.76, 0.86, 1.0), "accent": (0.86, 0.92, 0.96, 1.0), "segments": 5},
    {"id": "ca_moi", "name": "Ca Moi", "rarity": "Common", "profile": "SmallFish", "scale": 0.9, "length": 2.6, "width": 0.6, "height": 0.7, "color": (0.55, 0.69, 0.82, 1.0), "accent": (0.80, 0.88, 0.96, 1.0), "segments": 5},
    {"id": "ca_he", "name": "Ca He", "rarity": "Common", "profile": "SmallFish", "scale": 0.95, "length": 2.3, "width": 0.75, "height": 0.95, "color": (1.0, 0.48, 0.18, 1.0), "accent": (1.0, 1.0, 1.0, 1.0), "segments": 5},
    {"id": "ca_vang", "name": "Ca Vang", "rarity": "Common", "profile": "SmallFish", "scale": 1.0, "length": 2.4, "width": 0.85, "height": 1.05, "color": (1.0, 0.76, 0.18, 1.0), "accent": (1.0, 0.92, 0.55, 1.0), "segments": 5},

    # Rare
    {"id": "ca_ngu", "name": "Ca Ngu", "rarity": "Rare", "profile": "LargeFish", "scale": 1.15, "length": 3.4, "width": 0.9, "height": 1.1, "color": (0.20, 0.45, 0.82, 1.0), "accent": (0.67, 0.84, 1.0, 1.0), "segments": 6},
    {"id": "ca_noc", "name": "Ca Noc", "rarity": "Rare", "profile": "SmallFish", "scale": 1.1, "length": 2.3, "width": 1.45, "height": 1.45, "color": (0.90, 0.78, 0.37, 1.0), "accent": (0.47, 0.86, 0.55, 1.0), "segments": 5, "spikes": True},
    {"id": "ca_kiem", "name": "Ca Kiem", "rarity": "Rare", "profile": "LargeFish", "scale": 1.25, "length": 4.2, "width": 0.8, "height": 1.0, "color": (0.27, 0.59, 0.96, 1.0), "accent": (0.82, 0.94, 1.0, 1.0), "segments": 6, "sword_snout": True},
    {"id": "ca_su_tu", "name": "Ca Su Tu", "rarity": "Rare", "profile": "LargeFish", "scale": 1.15, "length": 2.8, "width": 0.9, "height": 1.1, "color": (0.92, 0.29, 0.25, 1.0), "accent": (1.0, 0.86, 0.69, 1.0), "segments": 6, "spikes": True},

    # Epic
    {"id": "ca_duoi", "name": "Ca Duoi", "rarity": "Epic", "profile": "Ray", "scale": 1.35, "length": 3.2, "width": 3.6, "height": 0.45, "color": (0.37, 0.29, 0.69, 1.0), "accent": (0.69, 0.57, 1.0, 1.0), "segments": 6},
    {"id": "ca_chinh_dien", "name": "Ca Chinh Dien", "rarity": "Epic", "profile": "SeaSerpent", "scale": 1.3, "length": 5.2, "width": 0.6, "height": 0.65, "color": (0.24, 0.76, 1.0, 1.0), "accent": (1.0, 0.96, 0.37, 1.0), "segments": 9},
    {"id": "ca_barracuda", "name": "Ca Barracuda", "rarity": "Epic", "profile": "LargeFish", "scale": 1.4, "length": 4.4, "width": 0.75, "height": 0.9, "color": (0.51, 0.61, 0.71, 1.0), "accent": (0.75, 0.37, 1.0, 1.0), "segments": 6, "teeth": True},
    {"id": "bach_tuoc", "name": "Bach Tuoc", "rarity": "Epic", "profile": "Octopus", "scale": 1.35, "length": 2.2, "width": 1.7, "height": 2.0, "color": (0.84, 0.29, 0.57, 1.0), "accent": (1.0, 0.65, 0.82, 1.0), "segments": 6},

    # Legendary
    {"id": "ca_map_dau_bua", "name": "Ca Map Dau Bua", "rarity": "Legendary", "profile": "Shark", "scale": 1.55, "length": 4.6, "width": 1.05, "height": 1.2, "color": (0.47, 0.55, 0.65, 1.0), "accent": (1.0, 0.78, 0.25, 1.0), "segments": 7, "hammerhead": True, "teeth": True},
    {"id": "ca_map_ho", "name": "Ca Map Ho", "rarity": "Legendary", "profile": "Shark", "scale": 1.6, "length": 4.8, "width": 1.15, "height": 1.3, "color": (0.88, 0.61, 0.22, 1.0), "accent": (0.25, 0.22, 0.18, 1.0), "segments": 7, "teeth": True},
    {"id": "ca_mai_cheo", "name": "Ca Mai Cheo", "rarity": "Legendary", "profile": "SeaSerpent", "scale": 1.65, "length": 6.2, "width": 0.65, "height": 0.95, "color": (0.76, 0.90, 1.0, 1.0), "accent": (1.0, 0.29, 0.37, 1.0), "segments": 10},
    {"id": "muc_khong_lo", "name": "Muc Khong Lo", "rarity": "Legendary", "profile": "Octopus", "scale": 1.7, "length": 2.6, "width": 1.9, "height": 2.4, "color": (0.84, 0.25, 0.33, 1.0), "accent": (1.0, 0.76, 0.43, 1.0), "segments": 6},

    # Mythic
    {"id": "ca_map_yeu_tinh", "name": "Ca Map Yeu Tinh", "rarity": "Mythic", "profile": "Shark", "scale": 1.75, "length": 5.0, "width": 1.1, "height": 1.25, "color": (0.96, 0.45, 0.61, 1.0), "accent": (1.0, 0.22, 0.45, 1.0), "segments": 7, "teeth": True, "horn": True},
    {"id": "ca_map_mieng_rong", "name": "Ca Map Mieng Rong", "rarity": "Mythic", "profile": "Shark", "scale": 1.8, "length": 5.2, "width": 1.35, "height": 1.4, "color": (0.33, 0.22, 0.45, 1.0), "accent": (1.0, 0.41, 0.69, 1.0), "segments": 7, "teeth": True},
    {"id": "muc_nam_cuc", "name": "Muc Khong Lo Nam Cuc", "rarity": "Mythic", "profile": "Octopus", "scale": 1.85, "length": 2.8, "width": 2.1, "height": 2.7, "color": (0.69, 0.18, 0.37, 1.0), "accent": (0.51, 0.94, 1.0, 1.0), "segments": 6},

    # Sea God
    {"id": "kraken", "name": "Kraken", "rarity": "Sea God", "profile": "Octopus", "scale": 2.05, "length": 3.2, "width": 2.5, "height": 3.2, "color": (0.08, 0.69, 0.67, 1.0), "accent": (0.33, 1.0, 0.92, 1.0), "segments": 7, "horns": True},
    {"id": "ran_bien", "name": "Ran Bien Khong Lo", "rarity": "Sea God", "profile": "SeaSerpent", "scale": 2.1, "length": 7.5, "width": 0.95, "height": 1.0, "color": (0.14, 0.82, 0.73, 1.0), "accent": (1.0, 0.92, 0.39, 1.0), "segments": 12, "spikes": True},

    # Secret
    {"id": "megalodon", "name": "Megalodon", "rarity": "Secret", "profile": "Shark", "scale": 2.35, "length": 6.4, "width": 1.7, "height": 1.9, "color": (0.31, 0.18, 0.20, 1.0), "accent": (1.0, 0.33, 0.16, 1.0), "segments": 8, "teeth": True, "spikes": True},
    {"id": "mosasaurus", "name": "Mosasaurus", "rarity": "Secret", "profile": "SeaSerpent", "scale": 2.4, "length": 7.2, "width": 1.4, "height": 1.45, "color": (0.18, 0.41, 0.37, 1.0), "accent": (1.0, 0.51, 0.20, 1.0), "segments": 10, "teeth": True},

    # OG (Custom flagship designs)
    {"id": "leviathan", "name": "Leviathan", "rarity": "OG", "profile": "SeaSerpent", "scale": 2.75, "length": 9.5, "width": 1.25, "height": 1.35, "color": (0.08, 0.10, 0.26, 1.0), "accent": (0.35, 0.90, 1.0, 1.0), "energy": (0.58, 0.25, 1.0, 1.0), "segments": 14, "horns": True, "spikes": True, "teeth": True},
    {"id": "ca_map_trang", "name": "Great White Shark", "rarity": "OG", "profile": "Shark", "scale": 2.65, "length": 6.8, "width": 1.75, "height": 1.95, "color": (0.48, 0.53, 0.58, 1.0), "belly": (0.95, 0.96, 0.98, 1.0), "accent": (1.0, 0.88, 0.29, 1.0), "segments": 8, "teeth": True},
    {"id": "orca", "name": "Orca", "rarity": "OG", "profile": "Whale", "scale": 2.7, "length": 6.6, "width": 1.7, "height": 1.9, "color": (0.08, 0.09, 0.11, 1.0), "belly": (0.97, 0.97, 0.98, 1.0), "accent": (1.0, 1.0, 1.0, 1.0), "segments": 8, "eye_patch": True},
    {"id": "ca_voi_xanh", "name": "Blue Whale", "rarity": "OG", "profile": "Whale", "scale": 2.9, "length": 8.8, "width": 2.1, "height": 2.1, "color": (0.22, 0.48, 0.72, 1.0), "belly": (0.78, 0.86, 0.94, 1.0), "accent": (0.55, 0.75, 0.92, 1.0), "segments": 9, "throat_grooves": True},
]
