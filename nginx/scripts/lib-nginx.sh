# shellcheck shell=bash
nginx_is_openresty() {
  docker exec nginx-lb nginx -v 2>&1 | grep -qi openresty
}

nginx_compose() {
  if nginx_is_openresty; then
    docker compose -f docker-compose.openresty.yml "$@"
  else
    docker compose "$@"
  fi
}
