"""Makes every logo and icon file from the two official pictures.

    python tool/make_brand_images.py        (needs Pillow and numpy)

Nothing is redrawn or recolored: the script only removes the white background,
cuts, and changes the size. The bottom line of faculty_logo_original.png is cut
off at both sides, so the clean logo stops above it.
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / 'android/app/src/main/res'
IOS = ROOT / 'ios/Runner/Assets.xcassets'
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
WHITE = (255, 255, 255, 255)

# Rows and columns of faculty_logo_original.png (474 x 472).
ARCH = (138, 20, 378)  # left, top, right
END_OF_NAME = 330  # under "كلية الذكاء الاصطناعي", above the cut words
END_OF_HEAD = 230  # above "Faculty of"


def without_white(picture: Image.Image) -> Image.Image:
    """White becomes transparent. On white the result looks like the original."""
    rgb = np.asarray(picture.convert('RGB')).astype(float) / 255
    alpha = 1 - rgb.min(axis=2)
    alpha = np.clip((alpha - 0.06) / 0.94, 0, 1)  # The noise of the old JPEG.
    safe = np.maximum(alpha, 1e-3)[..., None]
    color = np.clip((rgb - (1 - safe)) / safe, 0, 1)
    return Image.fromarray((np.dstack([color, alpha]) * 255).round().astype('uint8'), 'RGBA')


def trimmed(picture: Image.Image) -> Image.Image:
    solid = picture.getchannel('A').point(lambda a: 255 if a > 24 else 0)
    return picture.crop(solid.getbbox())


def resized(picture: Image.Image, width: float, height: float) -> Image.Image:
    size = (max(1, round(width)), max(1, round(height)))
    return picture.convert('RGBa').resize(size, Image.LANCZOS).convert('RGBA')


def centered(picture: Image.Image, canvas: int, height: float, background=(0, 0, 0, 0)):
    result = Image.new('RGBA', (canvas, canvas), background)
    small = resized(picture, height * picture.width / picture.height, height)
    result.alpha_composite(small, ((canvas - small.width) // 2, (canvas - small.height) // 2))
    return result


def cut(canvas: int, shape: str) -> Image.Image:
    """A smooth white shape for old launchers."""
    big = Image.new('L', (canvas * 4, canvas * 4), 0)
    draw, edge = ImageDraw.Draw(big), canvas * 4 // 24
    box = (edge, edge, canvas * 4 - edge, canvas * 4 - edge)
    if shape == 'round':
        draw.ellipse(box, fill=255)
    else:
        draw.rounded_rectangle(box, radius=canvas * 4 // 5, fill=255)
    result = Image.new('RGBA', (canvas, canvas), WHITE)
    result.putalpha(big.resize((canvas, canvas), Image.LANCZOS))
    return result


def logo_card(university, faculty, scale: float) -> Image.Image:
    """The same card as LogoCard in lib/core/widgets/brand.dart."""
    height, side, top, radius = (round(v * scale) for v in (60, 16, 14, 20))
    logos = [resized(p, height * p.width / p.height, height) for p in (university, faculty)]
    width = sum(p.width for p in logos) + 4 * side + round(scale)
    big = Image.new('L', (width * 4, (height + 2 * top) * 4), 0)
    ImageDraw.Draw(big).rounded_rectangle(
        (0, 0, big.width - 1, big.height - 1), radius=radius * 4, fill=255)
    card = Image.new('RGBA', (width, height + 2 * top), WHITE)
    card.alpha_composite(logos[0], (side, top))
    line = 2 * side + logos[0].width
    ImageDraw.Draw(card).rectangle(
        (line, top + round(6 * scale), line + round(scale) - 1, top + height - round(6 * scale)),
        fill=(220, 226, 236, 255))
    card.alpha_composite(logos[1], (line + round(scale) + side, top))
    card.putalpha(big.resize(card.size, Image.LANCZOS))
    return card


def save(picture: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    picture.save(path, optimize=True)


def main() -> None:
    images = ROOT / 'assets/images'
    original = without_white(Image.open(images / 'faculty_logo_original.png'))
    left, top, right = ARCH
    faculty = trimmed(original.crop((left, top, right, END_OF_NAME)))
    emblem = trimmed(original.crop((left, top, right, END_OF_HEAD)))
    university = trimmed(Image.open(images / 'university_logo.png').convert('RGBA'))
    save(faculty, ROOT / 'assets/logos/faculty_logo.png')
    save(resized(university, 480 * university.width / university.height, 480),
         ROOT / 'assets/logos/university_logo.png')

    # Android. The visible part of an adaptive icon is 72 of 108 dp and the
    # safe circle is 66 dp wide; at 44 dp high the emblem is inside it.
    one_color = Image.new('RGBA', emblem.size, WHITE)
    one_color.putalpha(emblem.getchannel('A'))
    for name, scale in DENSITIES.items():
        folder, canvas, old = RES / f'mipmap-{name}', round(108 * scale), round(48 * scale)
        save(centered(emblem, canvas, 44 * scale), folder / 'ic_launcher_foreground.png')
        save(centered(one_color, canvas, 44 * scale), folder / 'ic_launcher_monochrome.png')
        for shape, file in (('square', 'ic_launcher'), ('round', 'ic_launcher_round')):
            icon = cut(old, shape)
            icon.alpha_composite(centered(emblem, old, 30 * scale))
            save(icon, folder / f'{file}.png')

    # The native splash before Android 12. Newer phones draw a splash icon in
    # different sizes, so there it is plain blue and the app shows the card.
    card = logo_card(university, faculty, 4)
    save(card, RES / 'drawable-xxxhdpi/splash_card.png')
    print('card in dp:', card.width / 4, card.height / 4)

    # iOS. The icon has no transparency; iOS cuts the corners itself.
    for entry in json.loads((IOS / 'AppIcon.appiconset/Contents.json').read_text())['images']:
        size = round(float(entry['size'].split('x')[0]) * int(entry['scale'][0]))
        save(centered(emblem, size, size * 0.64, WHITE).convert('RGB'),
             IOS / 'AppIcon.appiconset' / entry['filename'])
    launch = IOS / 'LaunchImage.imageset'
    entries = []
    for scale in (1, 2, 3):
        file = 'LaunchImage.png' if scale == 1 else f'LaunchImage@{scale}x.png'
        save(logo_card(university, faculty, scale), launch / file)
        entries.append({'idiom': 'universal', 'filename': file, 'scale': f'{scale}x'})
    (launch / 'Contents.json').write_text(json.dumps(
        {'images': entries, 'info': {'version': 1, 'author': 'xcode'}}, indent=2) + '\n')


if __name__ == '__main__':
    main()
