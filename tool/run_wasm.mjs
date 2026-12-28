// Run a Dart SDK-generated WASM application in Node 24+.
import { readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const base = resolve(process.argv[2]);
const { compile } = await import(pathToFileURL(base + '.mjs').href);
const app = await (await compile(await readFile(base + '.wasm'))).instantiate({});
app.invokeMain();
