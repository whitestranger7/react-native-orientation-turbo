import reactNative from '@react-native/eslint-config/flat';
import prettierConfig from 'eslint-config-prettier/flat';
import prettier from 'eslint-plugin-prettier';
import { defineConfig } from 'eslint/config';

export default defineConfig([
  ...reactNative,
  prettierConfig,
  {
    plugins: { prettier },
    rules: {
      'react/react-in-jsx-scope': 'off',
      'prettier/prettier': 'error',
    },
  },
  {
    files: ['**/*.mjs'],
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'module',
    },
  },
  {
    ignores: ['node_modules/', 'lib/', '**/build/'],
  },
]);
