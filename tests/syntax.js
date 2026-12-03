const fs = require('fs'); const luaparse = require('luaparse');
let ok = true;
for (const f of process.argv.slice(2)) {
  try { luaparse.parse(fs.readFileSync(f, 'utf8'), { luaVersion: '5.1' }); console.log('ok', f.split('/').pop()); }
  catch (e) { ok = false; console.log('ERRO', f, e.message); }
}
process.exit(ok ? 0 : 1);
