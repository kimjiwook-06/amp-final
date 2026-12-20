const fs = require('node:fs');
const path = require('node:path');
const jsonServer = require('json-server');

const database = process.env.DB_PATH || path.join(__dirname, 'db.local.json');
if (!fs.existsSync(database)) {
  fs.copyFileSync(path.join(__dirname, 'db.json'), database, fs.constants.COPYFILE_EXCL);
}
const app = jsonServer.create();
const router = jsonServer.router(database);
app.use(jsonServer.defaults());
app.use(jsonServer.bodyParser);
app.get('/__eodi_health', (_req, res) => res.type('text').send('eodi-final-v2'));

app.use('/items', (req, res, next) => {
  if (req.method === 'POST') {
    const id = req.body?.id;
    if (!Number.isSafeInteger(id) || id < 1) {
      return res.status(400).json({ error: 'A numeric request id is required.' });
    }
    // If the first response was lost, resending this form returns the same record.
    const previous = router.db.get('items').find({ id }).value();
    if (previous) return res.status(200).json(previous);
  }
  if (req.method === 'POST' || req.method === 'PATCH') {
    for (const [field, max] of [['name', 40], ['location', 80]]) {
      if (req.method === 'PATCH' && !(field in req.body)) continue;
      const value = req.body[field];
      if (typeof value !== 'string' || !value.trim() || value.length > max) {
        return res.status(400).json({ error: field + ' is invalid.' });
      }
    }
    if ('photo' in req.body && (
      typeof req.body.photo !== 'string' || req.body.photo.length > 2000096
    )) return res.status(400).json({ error: 'Photo is too large.' });
  }
  next();
});
app.use(router);
const port = Number(process.env.PORT || 3000);
const host = process.env.HOST || '127.0.0.1';
app.listen(port, host, () => console.log('Eodi json-server: http://' + host + ':' + port + '/items'));
