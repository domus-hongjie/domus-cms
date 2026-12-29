/**
 * article service
 */

import { factories } from '@strapi/strapi';

// Public REST reads only. The admin content manager uses the document service.
export default factories.createCoreService('api::article.article', () => ({
  async find(params: Record<string, any> = {}) {
    return super.find({
      ...params,
      status: 'published',
      filters: { $and: [params.filters || {}, { enabled: true }] },
      sort: params.sort || ['isPinned:desc', 'sort:desc', 'publishedAt:desc', 'id:desc'],
    });
  },
  async findOne(documentId: string, params: Record<string, any> = {}) {
    const { results } = await super.find({
      ...params,
      status: 'published',
      filters: { $and: [params.filters || {}, { documentId, enabled: true }] },
      pagination: { limit: 1, withCount: false },
    });
    return results[0] ?? null;
  },
}));
