FROM alpine:3.21 as builder
RUN mkdir /app
WORKDIR /app
RUN echo 'Asia/Manila' | tee /etc/timezone
RUN apk update && apk add --no-cache git libtool bash pkgconf automake autoconf pandoc-cli libevent-dev python3 c-ares libssl3 make build-base openssl-dev openssl
RUN git clone https://github.com/pgbouncer/pgbouncer.git
WORKDIR  /app/pgbouncer
RUN ./autogen.sh && ./configure && make && make install


FROM alpine:3.21
WORKDIR /app
COPY --from=builder /usr/local/bin/pgbouncer /usr/local/bin/pgbouncer
COPY --from=builder /usr/local/share/man/man1/pgbouncer.1 /usr/local/share/man/man1/pgbouncer.1
COPY --from=builder /usr/local/share/doc/pgbouncer /usr/local/share/doc/pgbouncer
COPY --from=builder /usr/local/share/man/man5/pgbouncer.5 /usr/local/share/man/man5/pgbouncer.5
RUN apk update && apk add --no-cache bash envsubst libevent pkgconf openssl
EXPOSE 5432
RUN adduser -D pgbouncer
RUN chown -R pgbouncer:pgbouncer /app
USER pgbouncer

CMD envsubst < users.txt > auth.txt && envsubst < pgbouncer.ini > config.ini &&  pgbouncer config.ini
