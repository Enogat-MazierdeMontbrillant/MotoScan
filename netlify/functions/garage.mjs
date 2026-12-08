import { getStore } from '@netlify/blobs';

const garageStore = getStore('motoscan-garages');
const idValide = /^[a-f0-9]{32}$/;

export default async (request) => {
  if (!['GET', 'PUT'].includes(request.method)) {
    return new Response('Method not allowed', { status: 405 });
  }

  const id = new URL(request.url).searchParams.get('id');
  if (!id || !idValide.test(id)) {
    return Response.json({ error: 'Invalid garage identifier.' }, { status: 400 });
  }

  const key = `garage:${id}`;
  if (request.method === 'GET') {
    const motos = await garageStore.get(key, { type: 'json' });
    return Response.json(
      { initialized: motos !== null, motos: motos ?? [] },
      { headers: { 'Cache-Control': 'no-store' } },
    );
  }

  let body;
  try {
    body = await request.json();
  } catch (error) {
    if (error instanceof SyntaxError) {
      return Response.json({ error: 'Invalid JSON body.' }, { status: 400 });
    }
    throw error;
  }
  if (
    !body ||
    !Array.isArray(body.motos) ||
    body.motos.some((moto) => !moto || typeof moto !== 'object' || Array.isArray(moto))
  ) {
    return Response.json({ error: 'Invalid garage data.' }, { status: 400 });
  }

  await garageStore.setJSON(key, body.motos);
  return Response.json({ ok: true }, { headers: { 'Cache-Control': 'no-store' } });
};
