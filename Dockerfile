FROM registry.access.redhat.com/hi/nginx:1.30.6 AS nginx-base

FROM registry.access.redhat.com/hi/nodejs:24.22.2-builder AS build
USER root
ENV PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
ADD . /usr/src/app
WORKDIR /usr/src/app
RUN npx yarn install --immutable && npx yarn build

# Get the default nginx.conf and set a fixed worker count
COPY --from=nginx-base /etc/nginx/nginx.conf /tmp/nginx.conf
RUN sed -i -E 's/^\s*worker_processes\s+[^;]+;/worker_processes 2;/' /tmp/nginx.conf \
 && grep -q '^worker_processes 2;' /tmp/nginx.conf

FROM nginx-base
COPY --from=build /usr/src/app/dist /usr/share/nginx/html
COPY --from=build /tmp/nginx.conf /etc/nginx/nginx.conf
USER 1001
ENTRYPOINT ["nginx", "-g", "daemon off;"]
