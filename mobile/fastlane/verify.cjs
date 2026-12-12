const path = require('node:path');
const fs = require('node:fs');
const {spawnSync} = require('node:child_process');
const {createHash} = require('node:crypto');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname,'..');
const apk = path.join(root,'build/app/outputs/flutter-apk/app-release.apk');
const aab = path.join(root,'build/app/outputs/bundle/release/app-release.aab');
const sdk = process.env.ANDROID_HOME || process.env.ANDROID_SDK_ROOT;
assert.ok(sdk,'Set ANDROID_HOME');
const buildTools = path.join(sdk,'build-tools',process.env.V2_BUILD_TOOLS || '36.0.0');
const windows = process.platform === 'win32';
const props = {};
if (!process.env.V2_KEYSTORE_FILE) {
  for (const line of fs.readFileSync(path.join(root,'android/key.properties'),'utf8').split(/\r?\n/)) {
    const i = line.indexOf('=');
    if (i>0) props[line.slice(0,i)] = line.slice(i+1);
  }
}
const store = process.env.V2_KEYSTORE_FILE || path.resolve(root,'android',props.storeFile);
const alias = process.env.V2_KEY_ALIAS || props.keyAlias;
const env = {...process.env,V2_VERIFY_PASS:process.env.V2_STORE_PASSWORD || props.storePassword};
function run(program,args) {
  const proc = spawnSync(program,args,{encoding:'utf8',windowsHide:true,env,maxBuffer:8*1024*1024});
  if (proc.error) throw proc.error;
  if (proc.status !== 0) throw Error(program+' verification failed ('+proc.status+'): '+(proc.stderr||proc.stdout).slice(0,900));
  return proc.stdout;
}
const normalize = digest => digest.replace(/[:\s]/g,'').toUpperCase();
const fingerprint = output => normalize(output.match(/SHA256:\s*([0-9A-F:]{64,95})/i)?.[1] || '');
const english = ['-J-Duser.language=en','-J-Duser.country=US'];
const key = ['-keystore',store,'-storepass:env','V2_VERIFY_PASS'];
const expected = fingerprint(run('keytool',[...english,'-list','-v',...key,'-alias',alias]));
assert.match(expected,/^[0-9A-F]{64}$/);
if (process.env.V2_CERT_SHA256) assert.equal(expected,normalize(process.env.V2_CERT_SHA256));
const signature = run('java',['-jar',path.join(buildTools,'lib/apksigner.jar'),'verify','--verbose','--print-certs',apk]);
const signers = [...signature.matchAll(/Signer #\d+ certificate SHA-256 digest:\s*([a-f0-9]+)/gi)];
assert.equal(signers.length,1);
assert.equal(normalize(signers[0][1]),expected);
const manifest = run(path.join(buildTools,windows?'aapt.exe':'aapt'),['dump','badging',apk]);
assert.match(manifest,/package: name='vn\.firstaid\.community\.v2'/);
assert.doesNotMatch(manifest,/application-debuggable/);
run('jarsigner',[...english,'-verify','-strict',...key,aab,alias]);
const bundle = run('keytool',[...english,'-printcert','-jarfile',aab]);
assert.equal(fingerprint(bundle),expected);
const report = {
  applicationId:'vn.firstaid.community.v2',certificateSha256:expected,
  verifiedAt:new Date().toISOString(),signatures:'apksigner + jarsigner -strict',
  artifacts:[apk,aab].map(file=>({file:path.basename(file),size:fs.statSync(file).size,
    sha256:createHash('sha256').update(fs.readFileSync(file)).digest('hex')})),
};
fs.writeFileSync(path.join(root,'build/signature-report.json'),JSON.stringify(report,null,2)+'\n');
console.log(JSON.stringify(report,null,2));
