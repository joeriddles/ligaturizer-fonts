#!/usr/bin/env python
#
# Rebuild script for ligaturized fonts.
# Uses ligaturize.py to do the heavy lifting; this file basically just contains
# the mapping from input font paths to output fonts.

#### User configurable settings ####

# For the prefixed_fonts below, what word do we stick in front of the font name?
LIGATURIZED_FONT_NAME_PREFIX = "Liga"

# Should we copy some individual punctuations characters like &, ~, and <>,
# as well as ligatures? The full list is in ligatures.py.
# You can also override this (and OUTPUT_DIR) automatically by passing
# --copy-character-glyphs on the command line.
COPY_CHARACTER_GLYPHS = False

# If copying individual characters, how different in width (relative to the font
# we're ligaturizing) should they be before we attempt to width-correct them?
# The default (0.1) means to width-correct if they're +/- 10%. Values >1.0
# effectively disable this feature.
SCALE_CHARACTER_GLYPHS_THRESHOLD = 0.1

# Where to put the generated fonts.
OUTPUT_DIR = 'fonts/output/'

#### Fonts that should be prefixed with "Liga" when ligaturized. ####
# Don't put fonts licensed under UFL here, and don't put fonts licensed under
# SIL OFL here either unless they haven't specified a Reserved Font Name.

prefixed_fonts = [
  # UBUNTU FONT LICENCE
  'fonts/UbuntuSansMonoNerdFont/*.ttf'
]

#### Proportional fonts, with the family name of the ligaturized version. ####
# SIL OFL fonts are fine here if they don't specify a Reserved Font Name.

proportional_fonts = {
  # SIL OFL, no Reserved Font Name
  'fonts/BricolageGrotesque/*.ttf': 'Liga Bricolage Grotesque',
}

#### No user serviceable parts below this line. ####

import os
import sys
from glob import glob

from ligaturize import ligaturize_font

if '--copy-character-glyphs' in sys.argv:
  COPY_CHARACTER_GLYPHS=True
  OUTPUT_DIR='fonts/output-with-characters'

# --only=TEXT builds just the patterns that contain TEXT, ignoring case.
only = next((arg[len('--only='):] for arg in sys.argv if arg.startswith('--only=')), '')

os.makedirs(OUTPUT_DIR, exist_ok=True)

def find_fonts(pattern):
  if only.lower() not in pattern.lower():
    return []
  files = glob(pattern)
  if not files:
    print("Error: pattern '%s' didn't match any files." % pattern)
    sys.exit(1)
  return sorted(files)

for pattern in prefixed_fonts:
  for input_file in find_fonts(pattern):
    ligaturize_font(
      input_file, ligature_font_file=None, output_dir=OUTPUT_DIR,
      prefix=LIGATURIZED_FONT_NAME_PREFIX, output_name=None,
      copy_character_glyphs=COPY_CHARACTER_GLYPHS,
      scale_character_glyphs_threshold=SCALE_CHARACTER_GLYPHS_THRESHOLD)

for pattern, output_name in proportional_fonts.items():
  for input_file in find_fonts(pattern):
    # Copied character glyphs are fixed-width, so never copy them here.
    ligaturize_font(
      input_file, ligature_font_file=None, output_dir=OUTPUT_DIR,
      prefix=None, output_name=output_name, proportional=True,
      copy_character_glyphs=False,
      scale_character_glyphs_threshold=SCALE_CHARACTER_GLYPHS_THRESHOLD)
