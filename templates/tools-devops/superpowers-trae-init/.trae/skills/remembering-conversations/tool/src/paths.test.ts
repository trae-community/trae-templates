import { afterEach, describe, expect, it } from 'vitest';
import path from 'path';
import { getDbPath, getSuperpowersDir } from './paths.js';

const ORIGINAL_ENV = {
  TEST_DB_PATH: process.env.TEST_DB_PATH,
  PERSONAL_SUPERPOWERS_DIR: process.env.PERSONAL_SUPERPOWERS_DIR,
  XDG_CONFIG_HOME: process.env.XDG_CONFIG_HOME
};

afterEach(() => {
  for (const [name, value] of Object.entries(ORIGINAL_ENV)) {
    if (value === undefined) {
      delete process.env[name];
    } else {
      process.env[name] = value;
    }
  }
});

describe('conversation search paths', () => {
  it('uses TEST_DB_PATH as an isolated database override', () => {
    process.env.TEST_DB_PATH = path.join('/tmp', 'conversation-search', 'isolated.sqlite');
    process.env.PERSONAL_SUPERPOWERS_DIR = path.join('/tmp', 'ignored-superpowers-home');

    expect(getDbPath()).toBe(process.env.TEST_DB_PATH);
  });

  it('prefers PERSONAL_SUPERPOWERS_DIR over XDG_CONFIG_HOME', () => {
    delete process.env.TEST_DB_PATH;
    process.env.PERSONAL_SUPERPOWERS_DIR = path.join('/tmp', 'personal-superpowers');
    process.env.XDG_CONFIG_HOME = path.join('/tmp', 'xdg-config');

    expect(getSuperpowersDir()).toBe(process.env.PERSONAL_SUPERPOWERS_DIR);
    expect(getDbPath()).toBe(path.join(process.env.PERSONAL_SUPERPOWERS_DIR, 'conversation-index', 'db.sqlite'));
  });
});
