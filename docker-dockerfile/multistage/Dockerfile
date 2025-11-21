ARG SERVE_DIR=public
ARG HOST_DATA_DIR=${SERVE_DIR}


FROM gcc:latest AS builder

ARG SERVE_DIR
ARG HOST_DATA_DIR

ADD https://github.com/undeadevs/web-cerver.git web-cerver

RUN gcc -static -o ./web-cerver/main.out ./web-cerver/main.c


FROM alpine:latest

ARG SERVE_DIR
ARG HOST_DATA_DIR

COPY --from=builder /web-cerver/main.out /

WORKDIR ${SERVE_DIR}

RUN addgroup -S undeadevs
RUN adduser -S undeadevs undeadevs
RUN chown -R undeadevs:undeadevs .
RUN chown undeadevs:undeadevs /main.out

USER undeadevs

COPY ${HOST_DATA_DIR} .

VOLUME ${SERVE_DIR}

EXPOSE 3000

ENTRYPOINT ["/main.out"]
CMD ["."]
