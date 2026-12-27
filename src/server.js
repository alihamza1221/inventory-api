const app = require('./app');

const port = Number(process.env.PORT) || 3000;
const server = app.listen(port, () => console.log(`Inventory API listening on port ${port}`));

// Let `docker stop` finish quickly and cleanly.
process.on('SIGTERM', () => server.close(() => process.exit(0)));
