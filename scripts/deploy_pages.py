#!/usr/bin/env python3
"""Deploy dist/ to Cloudflare Pages via the Muse Cloudflare connector.

No secrets or account IDs live in this file: authentication is handled by
the connected Cloudflare account in Muse (`/opt/hatch/bin/cloudflare`), and
the account is resolved server-side. Outside Muse, prefer the standard
routes in docs/DEPLOYMENT.md (Pages direct upload or `wrangler pages deploy`).

Usage: python3 scripts/deploy_pages.py
"""
import base64, gzip, json, subprocess, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
html = (root / "dist/index.html").read_bytes()
b64 = base64.b64encode(gzip.compress(html, 9)).decode()
redirects = (root / "dist/_redirects").read_text()
js = """
async () => {
  const GZ = "__B64__";
  const gzBytes = Uint8Array.from(atob(GZ), c => c.charCodeAt(0));
  const stream = new Blob([gzBytes]).stream().pipeThrough(new DecompressionStream("gzip"));
  const raw = new Uint8Array(await new Response(stream).arrayBuffer());
  let bin = ""; for (let i=0;i<raw.length;i+=8192) bin += String.fromCharCode(...raw.subarray(i,i+8192));
  const B64 = btoa(bin);
  const REDIRECTS = __REDIRECTS__;
  const name = "skillbridge-ai";
  let project;
  try {
    project = (await cloudflare.request({method:"POST", path:`/accounts/${accountId}/pages/projects`, body:{name, production_branch:"main"}})).result;
  } catch(e) {
    project = (await cloudflare.request({method:"GET", path:`/accounts/${accountId}/pages/projects/${name}`})).result;
  }
  const tok = (await cloudflare.request({method:"GET", path:`/accounts/${accountId}/pages/projects/${name}/upload-token`})).result;
  const jwt = tok.jwt;
  const enc = new TextEncoder();
  const digest = await crypto.subtle.digest("SHA-256", enc.encode(B64 + "html"));
  const hash = [...new Uint8Array(digest)].map(x=>x.toString(16).padStart(2,"0")).join("").slice(0,32);
  const H = {Authorization:`Bearer ${jwt}`, "Content-Type":"application/json"};
  const base = "https://api.cloudflare.com/client/v4/pages/assets";
  let r = await fetch(base+"/check-missing", {method:"POST", headers:H, body:JSON.stringify({hashes:[hash]})});
  let j = await r.json();
  const missing = (j.result || [hash]);
  let uploaded = null;
  if (missing.includes(hash)) {
    r = await fetch(base+"/upload", {method:"POST", headers:H, body:JSON.stringify([{key:hash, value:B64, metadata:{contentType:"text/html; charset=utf-8"}, base64:true}])});
    j = await r.json(); uploaded = {status:r.status, success:j.success, result:j.result, errors:j.errors};
    if (!j.success) return {stage:"upload", uploaded, hash};
  }
  r = await fetch(base+"/upsert-hashes", {method:"POST", headers:H, body:JSON.stringify({hashes:[hash]})});
  j = await r.json();
  const upsert = {status:r.status, success:j.success, errors:j.errors};
  const form = new FormData();
  form.append("manifest", JSON.stringify({"/index.html": hash}));
  form.append("branch", "main");
  form.append("_redirects", new Blob([REDIRECTS], {type:"text/plain"}), "_redirects");
  const dep = (await cloudflare.request({method:"POST", path:`/accounts/${accountId}/pages/projects/${name}/deployments`, body:form})).result;
  return {project:{name:project.name, subdomain:project.subdomain}, hash, uploaded, upsert,
          deployment:{id:dep.id, url:dep.url, environment:dep.environment,
                      stage:dep.latest_stage && dep.latest_stage.name,
                      stage_status:dep.latest_stage && dep.latest_stage.status}};
}
""".replace("__B64__", b64).replace("__REDIRECTS__", json.dumps(redirects))
payload = json.dumps({"code": js})
out = subprocess.run(["/opt/hatch/bin/cloudflare", "execute", "--arguments-json", payload],
                     capture_output=True, text=True, timeout=300)
print(out.stdout[-6000:])
print(out.stderr[-2000:])
