const fs = require('fs');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');
const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
const path = require('path');
const code = fs.readFileSync(path.join(__dirname, 'fixtures', 'import-code.txt'), 'utf8').trim();
const dataFile = path.join(__dirname, '..', 'Data.lua');
const prelude = `
function strsplit(sep, s, n) local a, b = s:find(sep, 1, true); if not a then return s end; return s:sub(1, a-1), s:sub(b+1) end
time = os.time
local ns = {}
local chunk = assert(loadfile(...))
chunk("RCLootCouncil_WowTracker", ns)
return ns
`;
const test = `
local ns = TEST_NS
local D = ns.Data
local db = {}
local code = CODE
local function check(cond, msg) if not cond then error("FALHOU: " .. msg) end print("ok  " .. msg) end
local ok, err = D.Import(db, code)
check(ok, "importa o codigo gerado pela API " .. tostring(err))
local s = D.Summary()
check(s.playerCount == 3 and s.itemCount == 4, "3 personagens e 4 itens")
check(D.Lookup("Dänne-Azralon", 242395) == D.STATE_BIS, "BiS de quem nao tem")
check(D.Lookup("Dänne-Azralon", 237567) == D.STATE_OBTAINED, "BiS ja obtido")
check(D.Lookup("Dänne-Azralon", 1) == D.STATE_NOT_BIS, "item que nao e BiS")
check(D.Lookup("Ninguem-Azralon", 242395) == D.STATE_NO_DATA, "candidato sem dado")
check(D.Lookup("Rhoghar-Quel'Thalas", 237728) == D.STATE_BIS, "realm com apostrofo")
check(D.Lookup("Rhoghar-QuelThalas", 237728) == D.STATE_BIS, "realm sem apostrofo casa igual")
check(D.Lookup("Ana-Area52", 111) == D.STATE_BIS, "realm com espaco no site")
local okWrapped = D.Import({}, code:sub(1, 30) .. "\\n  " .. code:sub(31))
check(okWrapped, "aceita quebra de linha e espacos no meio")
local okCut, errCut = D.Import({}, code:sub(1, -4))
check(not okCut and errCut:find("incompleto"), "recusa codigo cortado")
local okVer, errVer = D.Import({}, (code:gsub("^WT1", "WT2")))
check(not okVer and errVer:find("WT2"), "recusa outra versao")
local okJunk = D.Import({}, "qualquer coisa")
check(not okJunk, "recusa texto que nao e codigo")
local db2 = { code = db.code }
D.Load(db2)
check(D.Lookup("Dänne-Azralon", 242395) == D.STATE_BIS, "recarrega do SavedVariables")
D.Clear(db2)
check(not D.HasData() and db2.code == nil, "limpa")
check(D.Import({}, "WT1:1700000000:0:") and D.Summary().playerCount == 0, "codigo vazio valido")
check(D.IsStale(), "codigo de 2023 e velho")
local older = "WT1:1700000000:0:"
D.Load({}, code)
check(D.Source() == D.SOURCE_APP and D.Summary().playerCount == 3, "usa o BiS do app sem codigo colado")
D.Load({ code = older }, code)
check(D.Source() == D.SOURCE_APP, "app mais novo vence o colado")
D.Load({ code = code }, older)
check(D.Source() == D.SOURCE_PASTED and D.Summary().playerCount == 3, "colado mais novo vence o app")
D.Load({ code = code }, "lixo")
check(D.Source() == D.SOURCE_PASTED, "dado invalido do app e ignorado")
local db3 = {}
D.Load(db3, code)
D.Import(db3, older)
check(D.Source() == D.SOURCE_APP and db3.code == older, "importar codigo antigo nao troca o do app")
D.Clear(db3)
check(D.HasData() and D.Source() == D.SOURCE_APP, "limpar mantem o BiS do app")
`;
lauxlib.luaL_loadstring(L, to_luastring(prelude));
lua.lua_pushstring(L, to_luastring(dataFile));
if (lua.lua_pcall(L, 1, 1, 0) !== 0) { console.log(lua.lua_tojsstring(L, -1)); process.exit(1); }
lua.lua_setglobal(L, to_luastring('TEST_NS'));
lua.lua_pushstring(L, to_luastring(code)); lua.lua_setglobal(L, to_luastring('CODE'));
if (lauxlib.luaL_loadstring(L, to_luastring(test)) !== 0 || lua.lua_pcall(L, 0, 0, 0) !== 0) { console.log(lua.lua_tojsstring(L, -1)); process.exit(1); }
