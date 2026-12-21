/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import fs from 'fs';
import path from 'path';
import { require } from './require.js';

const globPkg = require('glob');

export const resolvePath = path.resolve;

/**
 * Combines path.resolve with glob patterns.
 */
export const resolveGlob = (...sections) => {
  const pattern = path.resolve(...sections).replace(/\\/g, '/');
  const unsafePaths = globPkg
    .sync(pattern, {
      strict: false,
      silent: true,
      windowsPathsNoEscape: true,
    })
    .map((match) => match.replace(/\\/g, '/'));
  const safePaths = [];
  for (let path of unsafePaths) {
    try {
      fs.statSync(path);
      safePaths.push(path);
    } catch {}
  }
  return safePaths;
};
