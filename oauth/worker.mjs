const headers = {'Cache-Control':'no-store','Referrer-Policy':'no-referrer','X-Content-Type-Options':'nosniff'};
const fail = (status=400) => new Response(null,{status,headers});
export async function handle(request, env, send=fetch) {
  const url = new URL(request.url);
  if (url.origin !== env.AUTH_ORIGIN || !env.GITHUB_CLIENT_SECRET || !env.GITHUB_CLIENT_ID) return fail(503);
  if (request.method === 'GET' && url.pathname === '/callback') {
    const p = url.searchParams;
    const state = p.get('state');
    if (p.getAll('state').length !== 1 || !/^[\w-]{43}$/.test(state)) return fail();
    const target = new URL('com.ub.ublearnplus://signin/callback');
    target.searchParams.set('state',state);
    if (p.has('error')) target.searchParams.set('error','denied');
    else if (p.getAll('code').length === 1 && /^[\w-]{1,256}$/.test(p.get('code'))) target.searchParams.set('code',p.get('code'));
    else return fail();
    return new Response(null,{status:302, headers:{...headers,Location:target.href}});
  }
  if (request.method !== 'POST' || url.pathname !== '/token' || url.search ||
      request.headers.get('Content-Type')?.split(';')[0] !== 'application/json' ||
      Number(request.headers.get('Content-Length')) > 4096) return fail();
  const data = await request.json().catch(()=>null);
  if (data?.client_id !== env.GITHUB_CLIENT_ID) return fail();
  const payload = {client_id:env.GITHUB_CLIENT_ID,client_secret:env.GITHUB_CLIENT_SECRET};
  if (typeof data.refresh_token === 'string' && /^ghr_[\w-]{1,512}$/.test(data.refresh_token) && !data.code) {
    Object.assign(payload,{grant_type:'refresh_token',refresh_token:data.refresh_token});
  } else if (typeof data.code === 'string' && /^[\w-]{1,256}$/.test(data.code) &&
             typeof data.code_verifier === 'string' && /^[\w-]{43}$/.test(data.code_verifier)) {
    Object.assign(payload,{code:data.code,code_verifier:data.code_verifier,redirect_uri:env.AUTH_ORIGIN+'/callback'});
  } else return fail();
  try {
    const res = await send('https://github.com/login/oauth/access_token',{
      method:'POST',redirect:'error',headers:{Accept:'application/json','Content-Type':'application/json'},
      body:JSON.stringify(payload),signal:AbortSignal.timeout(15000)
    });
    if (!res.ok) return fail(502);
    const {access_token,refresh_token,expires_in} = await res.json();
    if (!access_token?.startsWith('ghu_')) return fail(401);
    return Response.json({access_token,refresh_token,expires_in},{headers});
  } catch { return fail(502); }
}
export default {fetch:(req,env)=>handle(req,env)};
