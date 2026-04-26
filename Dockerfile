FROM --platform=linux/arm/v7 alpine:latest

RUN apk add --no-cache \
    bash bc bison diffutils elfutils-dev flex \
    g++ gcc git gzip linux-headers make ncurses-dev \
    openssl-dev openssl patch perl python3 rsync wget xz \
    zstd gmp-dev mpc1-dev mpfr-dev

WORKDIR /build

COPY orangepi.config .config
COPY build.sh .
COPY patches/ patches/
RUN chmod +x build.sh

CMD ["./build.sh"]
