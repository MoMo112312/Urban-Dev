// Local dev-only check: install luau-web@1.5.1 externally; pass its src/index.js path.
import fs from 'node:fs';
import {pathToFileURL} from 'node:url';
const {LuauState} = await import(pathToFileURL(process.argv[2]));
const state = await LuauState.createAsync({ print: console.log });
const read = file => fs.readFileSync(new URL('../'+file, import.meta.url), 'utf8').replaceAll('\r','');
const installer = read('InstallStage1.luau');
let harness = read('checks/session.luau');
try {
  state.loadstring(installer,'InstallStage1',true);
  state.loadstring(read('VerifyServer.luau'),'VerifyServer',true);
  for (const name of ['Config','ProfileService','PlotService','Bootstrap.server','Hud.client']) {
    const source = read('src/'+name+'.luau');
    state.loadstring(source,name,true);
    if (!installer.includes(source)) throw Error('Stale installer: '+name);
    harness = harness.replace('-- INSERT '+name, () => source);
  }
  console.log('PASS: installer, server verification, and five embedded script sources compile.');
  await state.loadstring(harness,'SessionChecks',true)();
} finally {
  state.destroy();
}
