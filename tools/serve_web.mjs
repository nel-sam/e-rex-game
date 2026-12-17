// Serve build/web locally with the routes and headers of
// staticwebapp.config.json, so caching and 404s behave as on Azure.
//   node tools/serve_web.mjs [port]
// Text files are compressed; fonts are not, because Azure may not do it.
import { createReadStream } from 'node:fs';
import { readFile, stat } from 'node:fs/promises';
import { createServer } from 'node:http';
import { extname, join, normalize } from 'node:path';
import { createBrotliCompress } from 'node:zlib';

const root = join(import.meta.dirname, '../build/web');
const port = Number(process.argv[2] ?? 8080);
const config = JSON.parse(await readFile(join(root, 'staticwebapp.config.json')));
const types = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.png': 'image/png',
  ...config.mimeTypes,
};
const compressible = new Set(['.html', '.js', '.mjs', '.json', '.bin']);

const matchers = config.routes.map(({ route, headers }) => {
  const pattern = route
    .replace(/[.]/g, '\\.')
    .replace(/\*/g, '.*')
    .replace(/\{(.+)\}/, (_, list) => `(${list.replaceAll(',', '|')})`);
  return { test: new RegExp(`^${pattern}$`), headers };
});

createServer(async (request, response) => {
  const path = normalize(decodeURIComponent(new URL(request.url, 'http://x').pathname));
  const file = join(root, path.endsWith('/') ? `${path}index.html` : path);
  const headers = {
    ...config.globalHeaders,
    ...matchers.find((m) => m.test.test(path))?.headers,
  };
  const found = file.startsWith(root) && (await stat(file).catch(() => null))?.isFile();
  if (!found) {
    response.writeHead(404, { 'content-type': 'text/plain' }).end('Not found');
    return;
  }
  const extension = extname(file);
  headers['content-type'] = types[extension] ?? 'application/octet-stream';
  const body = createReadStream(file);
  if (compressible.has(extension) && /\bbr\b/.test(request.headers['accept-encoding'] ?? '')) {
    headers['content-encoding'] = 'br';
    response.writeHead(200, headers);
    body.pipe(createBrotliCompress({ params: { 1: 5 } })).pipe(response);
  } else {
    response.writeHead(200, headers);
    body.pipe(response);
  }
}).listen(port, () => console.log(`http://localhost:${port}`));
