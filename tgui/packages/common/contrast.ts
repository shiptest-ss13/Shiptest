/** Converts a 0-255 sRGB channel to linear light, adapted from luminance() in functions.scss */
const linearizeChannel = (channel: number): number => {
  const scaled = channel / 255;
  return scaled < 0.03928
    ? scaled / 12.92
    : Math.pow((scaled + 0.055) / 1.055, 2.4);
};

/** WCAG contrast ratio between two relative luminances */
const getContrastRatio = (first: number, second: number): number =>
  (Math.max(first, second) + 0.05) / (Math.min(first, second) + 0.05);

/** Picks black or white text, based on WCAG guidelines */
export const getReadableTextColor = (background: string): string => {
  const hex = background.replace('#', '');
  const red = linearizeChannel(parseInt(hex.substring(0, 2), 16));
  const green = linearizeChannel(parseInt(hex.substring(2, 4), 16));
  const blue = linearizeChannel(parseInt(hex.substring(4, 6), 16));
  const luminance = 0.2126 * red + 0.7152 * green + 0.0722 * blue;

  const contrastWithWhite = getContrastRatio(luminance, 1);
  const contrastWithBlack = getContrastRatio(luminance, 0);

  return contrastWithWhite > contrastWithBlack ? '#ffffff' : '#000000';
};
