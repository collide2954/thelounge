# Build the context with ./source.sh first. The image holds the patched source from build/source.
FROM docker.io/library/node:24-bookworm-slim AS build
WORKDIR /src
COPY build/source .
RUN corepack enable && yarn --frozen-lockfile --non-interactive
RUN NODE_ENV=production yarn build
# Keep the packages that the server needs to run.
RUN yarn --frozen-lockfile --non-interactive --production --ignore-scripts

FROM docker.io/library/node:24-bookworm-slim
ENV NODE_ENV=production THELOUNGE_HOME=/var/opt/thelounge
WORKDIR /opt/thelounge
COPY --from=build /src/index.js /src/package.json ./
COPY --from=build /src/node_modules ./node_modules
COPY --from=build /src/dist ./dist
COPY --from=build /src/public ./public
COPY fly/entrypoint.sh /usr/local/bin/entrypoint
RUN ln -s /opt/thelounge/index.js /usr/local/bin/thelounge
EXPOSE 9000
ENTRYPOINT ["entrypoint"]
CMD ["start"]
