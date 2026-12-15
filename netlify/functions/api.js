const { Pool } = require('pg');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: { rejectUnauthorized: false },
});

function json(statusCode, body) {
  return {
    statusCode,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
    body: JSON.stringify(body),
  };
}

exports.handler = async (event) => {
  const rawPath = event.path || '';
  const apiPath = rawPath
    .replace(/^\/\.netlify\/functions\/api/, '')
    .replace(/^\/api/, '') || '/';
  const qs = event.queryStringParameters || {};
  const method = (event.httpMethod || 'GET').toUpperCase();

  try {
    // GET /api/gereja
    if (method === 'GET' && (apiPath === '/gereja' || apiPath === '/gereja/')) {
      const q = (qs.q || '').trim();
      const kab = (qs.kabupaten || '').trim();

      let sql = `
        SELECT g.*, w.nama_wilayah, w.cakupan_area, p.nama_pendeta, p.no_telepon
        FROM gereja.unit_gereja g
        LEFT JOIN wilayah.wilayah_operasional w ON w.id_wilayah = g.id_wilayah
        LEFT JOIN gereja.pendeta p ON p.id_pendeta = g.id_pendeta
        WHERE 1=1
      `;
      const params = [];

      if (q) {
        params.push(`%${q}%`);
        const idx = params.length;
        sql += ` AND (g.nama_gereja ILIKE $${idx} OR g.alamat ILIKE $${idx} OR p.nama_pendeta ILIKE $${idx})`;
      }

      if (kab) {
        const k = kab.replace(/^(kota|kabupaten|kab\.?)\s+/i, '').replace(/\s+/g, '');
        if (k) {
          params.push(`%${k}%`);
          const idx = params.length;
          sql += ` AND (REPLACE(COALESCE(g.kabupaten, ''), ' ', '') ILIKE $${idx}
                    OR (g.kabupaten IS NULL AND REPLACE(w.cakupan_area, ' ', '') ILIKE $${idx}))`;
        }
      }

      sql += ' ORDER BY g.id_gereja ASC';
      const { rows } = await pool.query(sql, params);
      return json(200, { status: 200, message: 'Daftar gereja', total: rows.length, data: rows });
    }

    // GET /api/gereja/baduta?kabupaten=...
    if (method === 'GET' && apiPath === '/gereja/baduta') {
      const kab = (qs.kabupaten || '').trim();
      if (!kab) return json(400, { status: 400, messages: { error: 'Parameter kabupaten wajib diisi.' } });

      const base = (process.env.POSYANDU_API_URL || '').replace(/\/+$/, '');
      if (!base) {
        return json(502, { status: 502, error: 502, messages: { error: 'API baduta belum terhubung di mode cloud.' } });
      }
      return json(502, { status: 502, error: 502, messages: { error: 'API baduta tidak bisa dihubungi.' } });
    }

    // GET /api/kegiatan
    if (method === 'GET' && (apiPath === '/kegiatan' || apiPath === '/kegiatan/')) {
      const idGereja = /^\d+$/.test(qs.id_gereja || '') ? parseInt(qs.id_gereja, 10) : null;
      let sql = `
        SELECT k.*, g.nama_gereja
        FROM gereja.kegiatan_pendampingan k
        LEFT JOIN gereja.unit_gereja g ON g.id_gereja = k.id_gereja
      `;
      const params = [];
      if (idGereja) {
        params.push(idGereja);
        sql += ' WHERE k.id_gereja = $1';
      }
      sql += ' ORDER BY k.id_kegiatan DESC';
      const { rows } = await pool.query(sql, params);
      return json(200, { status: 200, message: 'Daftar kegiatan pendampingan', total: rows.length, data: rows });
    }

    return json(404, { status: 404, message: 'Endpoint tidak ditemukan.' });
  } catch (err) {
    return json(500, { status: 500, message: 'Terjadi kesalahan server.', detail: err.message });
  }
};
