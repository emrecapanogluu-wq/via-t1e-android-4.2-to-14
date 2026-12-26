#!/usr/bin/env python3
import math
import os
import zipfile
from fontTools.ttLib import TTFont
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

W, H = 1600, 640          # 2x supersampled canvas
OUT_W, OUT_H = 800, 320   # crisp LANCZOS output frames
DISP_W, DISP_H, FPS = 1280, 512, 30


def load_font(woff2_path: str, ttf_out: str, size: int) -> ImageFont.FreeTypeFont:
    font = TTFont(woff2_path)
    # Set named weight axis to Bold (700) if variable font
    if "fvar" in font:
        from fontTools.varLib.instancer import instantiateVariableFont
        font = instantiateVariableFont(font, {"wght": 730})
    font.save(ttf_out)
    return ImageFont.truetype(ttf_out, size)


def ease_out_cubic(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return 1.0 - (1.0 - t) ** 3


def ease_in_out_sine(t: float) -> float:
    return 0.5 - 0.5 * math.cos(math.pi * max(0.0, min(1.0, t)))


def draw_mark_polygons(ox: float, oy: float, scale: float, sep: float = 0.0):
    """Official CyberVisir 48x48 interlocking geometric paths:
       Upper: M9 3 h36 v36 H33 V15 H9 V3 Z
       Lower: M3 15 h12 v18 h18 v12 H3 V15 Z
    """
    u_dx, u_dy = sep * 18.0, -sep * 18.0
    l_dx, l_dy = -sep * 18.0, sep * 18.0

    upper_pts = [(9, 3), (45, 3), (45, 39), (33, 39), (33, 15), (9, 15)]
    lower_pts = [(3, 15), (15, 15), (15, 33), (33, 33), (33, 45), (3, 45)]

    up = [(ox + u_dx + x * scale, oy + u_dy + y * scale) for x, y in upper_pts]
    lo = [(ox + l_dx + x * scale, oy + l_dy + y * scale) for x, y in lower_pts]
    return up, lo


def render_frame(
    font_main: ImageFont.FreeTypeFont,
    font_sub: ImageFont.FreeTypeFont,
    intro_t: float,
    phase: float,
    flare: float = 0.0,
) -> Image.Image:
    # Base black canvas
    base = Image.new("RGBA", (W, H), (0, 0, 0, 255))

    alpha_master = ease_out_cubic(intro_t)
    sep = (1.0 - ease_out_cubic(min(1.0, intro_t * 1.15)))

    # Breathing luminescence factor (0..1)
    breath = 0.5 + 0.5 * math.sin(2.0 * math.pi * phase)
    glow_strength = (0.58 + 0.42 * breath + 0.45 * flare) * alpha_master

    # Layout geometry centered on 1600x640
    mark_scale = 3.55  # 48 * 3.55 = 170.4 px mark
    mark_w = 48.0 * mark_scale
    word = "cybervisir"
    dot = "."

    tmp_d = ImageDraw.Draw(base)
    wb = tmp_d.textbbox((0, 0), word, font=font_main)
    db = tmp_d.textbbox((0, 0), dot, font=font_main)
    word_w = wb[2] - wb[0]
    dot_w = db[2] - db[0]
    gap = 46.0

    total_w = mark_w + gap + word_w + dot_w + 6.0
    start_x = (W - total_w) * 0.5
    mark_y = (H - mark_w) * 0.5 - 16.0
    up_poly, lo_poly = draw_mark_polygons(start_x, mark_y, mark_scale, sep=sep)

    text_x = start_x + mark_w + gap - wb[0]
    # Vertically align wordmark optical center with mark center
    text_y = mark_y + mark_w * 0.5 - (wb[1] + wb[3]) * 0.5 - 4.0
    dot_x = text_x + word_w + 4.0

    # 1. Ambient translucent backlight aura (shines THROUGH the frosted glass shapes!)
    aura = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ad = ImageDraw.Draw(aura)
    cx_m = int(start_x + mark_w * 0.5)
    cy_m = int(mark_y + mark_w * 0.5)
    ad.ellipse(
        (cx_m - 175, cy_m - 145, cx_m + 210, cy_m + 145),
        fill=(180, 235, 98, int(68 * glow_strength)),
    )
    ad.ellipse(
        (int(start_x + total_w * 0.52) - 360, cy_m - 110, int(start_x + total_w * 0.52) + 360, cy_m + 110),
        fill=(88, 225, 195, int(36 * glow_strength)),
    )
    dot_cx = int(dot_x + dot_w * 0.55)
    dot_cy = int(text_y + wb[3] - 16)
    dot_pulse = 0.5 + 0.5 * math.sin(2.0 * math.pi * (phase - 0.18))
    ad.ellipse(
        (dot_cx - 75, dot_cy - 75, dot_cx + 75, dot_cy + 75),
        fill=(212, 235, 98, int((75 + 65 * dot_pulse) * alpha_master)),
    )
    aura = aura.filter(ImageFilter.GaussianBlur(radius=62))
    base = Image.alpha_composite(base, aura)

    # 2. Outer contour luminescence (bloom halo from the mark & wordmark)
    bloom = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(bloom)
    bd.polygon(up_poly, fill=(212, 235, 98, int(150 * glow_strength)))
    bd.polygon(lo_poly, fill=(110, 235, 205, int(145 * glow_strength)))
    bd.text((text_x, text_y), word, font=font_main, fill=(205, 240, 225, int(92 * glow_strength)))
    bd.text((dot_x, text_y), dot, font=font_main, fill=(212, 235, 98, int(220 * glow_strength)))

    bloom_wide = bloom.filter(ImageFilter.GaussianBlur(radius=34))
    bloom_tight = bloom.filter(ImageFilter.GaussianBlur(radius=11))
    base = Image.alpha_composite(base, bloom_wide)
    base = Image.alpha_composite(base, bloom_tight)

    # 3. Translucent Frosted Glass Layer ("saydam görünüş")
    glass = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glass)

    # Semi-transparent glass fills so underlying aura & light sweep refract through them
    up_alpha = int((118 + 30 * breath) * alpha_master)
    lo_alpha = int((106 + 34 * breath) * alpha_master)
    word_alpha = int((152 + 36 * breath) * alpha_master)

    gd.polygon(up_poly, fill=(236, 246, 238, up_alpha))
    gd.polygon(lo_poly, fill=(212, 235, 98, lo_alpha))

    # Crisp luminous glass rim outlines (1.5-2px frosted edge highlight)
    rim_up_a = int((210 + 40 * breath) * alpha_master)
    rim_lo_a = int((225 + 30 * breath) * alpha_master)
    gd.line(up_poly + [up_poly[0]], fill=(245, 252, 246, rim_up_a), width=3)
    gd.line(lo_poly + [lo_poly[0]], fill=(224, 246, 128, rim_lo_a), width=3)

    # Translucent glass wordmark + glowing lime period
    gd.text(
        (text_x, text_y),
        word,
        font=font_main,
        fill=(242, 247, 244, word_alpha),
        stroke_width=2,
        stroke_fill=(255, 255, 255, int(215 * alpha_master)),
    )
    gd.text(
        (dot_x, text_y),
        dot,
        font=font_main,
        fill=(218, 242, 104, int(245 * alpha_master)),
        stroke_width=2,
        stroke_fill=(245, 255, 180, int(250 * alpha_master)),
    )

    # 4. Animated Specular Shimmer Beam gliding across the translucent glass silhouettes
    mask = glass.split()[3]  # exact silhouette alpha mask
    sheen = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sheen)
    # Sweep x across [-260 .. W + 260]
    sweep_x = (start_x - 260.0) + (total_w + 520.0) * phase
    band_half = 135.0
    for step in range(-12, 13):
        frac = step / 12.0
        intensity = math.exp(-3.2 * frac * frac)
        bx = sweep_x + frac * band_half
        col_a = int(135 * intensity * alpha_master * (1.0 + 0.5 * flare))
        sd.line(
            [(bx - 90, mark_y - 60), (bx + 90, mark_y + mark_w + 80)],
            fill=(238, 255, 195, min(255, col_a)),
            width=16,
        )
    sheen = sheen.filter(ImageFilter.GaussianBlur(radius=14))
    # Clip sheen strictly to the translucent glass shapes (with soft spill)
    sheen_r, sheen_g, sheen_b, sheen_a = sheen.split()
    clipped_a = ImageChops.multiply(sheen_a, mask)
    sheen_clipped = Image.merge("RGBA", (sheen_r, sheen_g, sheen_b, clipped_a))

    base = Image.alpha_composite(base, glass)
    base = Image.alpha_composite(base, sheen_clipped)

    # 5. Subtle translucent tagline beneath ("TECHNOLOGY  ·  DESIGN  ·  SECURITY")
    sub_alpha = int(105 * ease_in_out_sine(max(0.0, (intro_t - 0.35) / 0.65)) * (0.82 + 0.18 * breath))
    if sub_alpha > 4:
        sub_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sub_d = ImageDraw.Draw(sub_layer)
        sub_txt = "T E C H N O L O G Y   ·   D E S I G N   ·   S E C U R I T Y"
        sb = sub_d.textbbox((0, 0), sub_txt, font=font_sub)
        sx = (W - (sb[2] - sb[0])) * 0.5
        sy = mark_y + mark_w + 46.0
        sub_d.text((sx, sy), sub_txt, font=font_sub, fill=(198, 214, 202, sub_alpha))
        base = Image.alpha_composite(base, sub_layer)

    out = base.convert("RGB").resize((OUT_W, OUT_H), Image.Resampling.LANCZOS)
    return out


def main():
    woff2 = "/tmp/manrope.woff2"
    ttf_bold = "/tmp/manrope-bold.ttf"
    font_main = load_font(woff2, ttf_bold, 146)
    font_sub = ImageFont.truetype(ttf_bold, 22)

    work = "/tmp/cv_bootanim"
    for p in ["part0", "part1", "part2"]:
        os.makedirs(os.path.join(work, p), exist_ok=True)

    # part0: 30 frames (1.0s translucent glass assembly + glow ignition)
    n0 = 30
    for i in range(n0):
        t = (i + 1) / n0
        ph = 0.15 * t
        img = render_frame(font_main, font_sub, intro_t=t, phase=ph, flare=0.15 * math.sin(math.pi * t))
        img.save(os.path.join(work, "part0", f"{i:03d}.png"), format="PNG", optimize=True)

    # part1: 60 frames (2.0s seamless loop of breathing luminescence + glass light sweep)
    n1 = 60
    for i in range(n1):
        ph = (0.15 + i / n1) % 1.0
        img = render_frame(font_main, font_sub, intro_t=1.0, phase=ph, flare=0.0)
        img.save(os.path.join(work, "part1", f"{i:03d}.png"), format="PNG", optimize=True)

    # part2: 18 frames (0.6s bright luminescence settle)
    n2 = 18
    for i in range(n2):
        t = i / max(1, n2 - 1)
        ph = (0.15 + 0.25 * t) % 1.0
        fl = 0.55 * math.sin(math.pi * t)
        img = render_frame(font_main, font_sub, intro_t=1.0, phase=ph, flare=fl)
        img.save(os.path.join(work, "part2", f"{i:03d}.png"), format="PNG", optimize=True)

    desc = f"{DISP_W} {DISP_H} {FPS}\nc 1 0 part0\nc 0 0 part1\nc 1 0 part2\n"
    desc_path = os.path.join(work, "desc.txt")
    with open(desc_path, "w", encoding="ascii", newline="\n") as f:
        f.write(desc)

    zip_out = "/work/bootanimation-cybervisir.zip"
    with zipfile.ZipFile(zip_out, "w", compression=zipfile.ZIP_STORED) as zf:
        zf.write(desc_path, "desc.txt")
        for part in ["part0", "part1", "part2"]:
            pdir = os.path.join(work, part)
            for fn in sorted(os.listdir(pdir)):
                zf.write(os.path.join(pdir, fn), f"{part}/{fn}")

    # Save 3 preview PNGs to /work/logs/ for visual inspection
    os.makedirs("/work/logs", exist_ok=True)
    for src, dst in [
        ("part0/010.png", "/work/logs/cv-anim-preview-intro.png"),
        ("part1/018.png", "/work/logs/cv-anim-preview-sweep.png"),
        ("part1/042.png", "/work/logs/cv-anim-preview-glow.png"),
    ]:
        Image.open(os.path.join(work, src)).save(dst)

    print("Generated:", zip_out, "size=", os.path.getsize(zip_out))


if __name__ == "__main__":
    main()
