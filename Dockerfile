# Build Strapi core and Domus CMS from the Fork, then keep only runtime artifacts.
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY . .
RUN node .yarn/releases/yarn-4.18.1.cjs install --immutable
RUN node .yarn/releases/yarn-4.18.1.cjs build:code
RUN node .yarn/releases/yarn-4.18.1.cjs workspace domus-cms build
RUN node .yarn/releases/yarn-4.18.1.cjs workspaces focus domus-cms --production
RUN find packages -mindepth 3 -maxdepth 3 -type d -name src -prune -exec rm -rf "{}" +
RUN find packages -type d \( -name test -o -name tests -o -name __tests__ \) -prune -exec rm -rf "{}" +
RUN rm -rf .yarn/cache .yarn/unplugged .yarn/install-state.gz

FROM node:22-bookworm-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/packages ./packages
COPY --from=build /app/package.json ./package.json
COPY --from=build /app/examples/domus-cms/package.json ./examples/domus-cms/package.json
COPY --from=build /app/examples/domus-cms/config ./examples/domus-cms/config
COPY --from=build /app/examples/domus-cms/src ./examples/domus-cms/src
COPY --from=build /app/examples/domus-cms/dist ./examples/domus-cms/dist
COPY --from=build /app/examples/domus-cms/public ./examples/domus-cms/public
WORKDIR /app/examples/domus-cms
EXPOSE 1337
CMD ["node", "/app/packages/core/strapi/bin/strapi.js", "start"]

