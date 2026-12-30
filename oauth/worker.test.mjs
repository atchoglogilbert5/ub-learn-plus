import test from 'node:test';
import assert from 'node:assert/strict';
import {handle} from './worker.mjs';
const origin='https://auth.example.org';
const env={AUTH_ORIGIN:origin,GITHUB_CLIENT_ID:'test',GITHUB_CLIENT_SECRET:'fixture'};
const state='a'.repeat(43);
test('only return the authorization code and state to the Android callback',async()=>{
 const res=await handle(new Request(origin+'/callback?code=abc&state='+state+'&next=https://example.com'),env);
 assert.equal(res.headers.get('Location'),'com.ub.ublearnplus://signin/callback?state='+state+'&code=abc');
 assert.equal(res.headers.get('Cache-Control'),'no-store');
 assert.equal((await handle(new Request(origin+'/callback?code=abc'),env)).status,400);
});
const post=body=>new Request(origin+'/token',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({client_id:'test',...body})});
test('exchange and refresh only through GitHub',async()=>{
 for(const data of [{code:'abc',code_verifier:state},{refresh_token:'ghr_fixture'}]){
 const res=await handle(post(data),env,async(url,options)=>{
 assert.equal(url,'https://github.com/login/oauth/access_token');
 assert.equal(options.redirect,'manual'); const p=Object.fromEntries(new URLSearchParams(options.body));
 assert.equal(p.client_secret,env.GITHUB_CLIENT_SECRET);
 if(data.code) assert.equal(p.code_verifier,state);
 else assert.equal(p.grant_type,'refresh_token');
 return Response.json({access_token:'ghu_fixture',private_field:'excluded'});
 });
 assert.deepEqual(await res.json(),{access_token:'ghu_fixture'});
 }
});
test('reject invalid exchanges',async()=>{
 for(const data of [{code:'abc'},{refresh_token:'bad'},{client_id:'other',code:'abc',code_verifier:state}]){
 assert.equal((await handle(post(data),env,()=>{throw Error()})).status,400);
 }
});
