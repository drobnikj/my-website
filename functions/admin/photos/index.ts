import { toImageUrl } from '../../lib/imageUrl';

/**
 * GET /admin/photos?destination_id=:id
 * Lists photos including hidden ones, which the public API leaves out.
 */
export const onRequestGet: PagesFunction<Env> = async ({ request, env }) => {
  const destinationId = new URL(request.url).searchParams.get('destination_id');
  const statement = destinationId
    ? env.DB.prepare('SELECT * FROM photos WHERE destination_id = ? ORDER BY sort_order, id').bind(destinationId)
    : env.DB.prepare('SELECT * FROM photos ORDER BY destination_id, sort_order, id');
  const { results } = await statement.all<{ full_url: string; thumb_url: string }>();

  return Response.json({
    data: results.map((photo) => ({
      ...photo,
      full_url: toImageUrl(photo.full_url),
      thumb_url: toImageUrl(photo.thumb_url),
    })),
  });
};
