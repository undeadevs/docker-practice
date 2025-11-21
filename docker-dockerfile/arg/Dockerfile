FROM gcc:latest

ENV PORT=80
ENV SERVE_DIR=public

ARG HOST_DATA_DIR=${SERVE_DIR}

ADD https://github.com/undeadevs/web-cerver.git web-cerver

RUN gcc -o ./web-cerver/main.out ./web-cerver/main.c

WORKDIR ${SERVE_DIR}

RUN useradd undeadevs
RUN chown -R undeadevs:undeadevs .

USER undeadevs

COPY ${HOST_DATA_DIR} .

VOLUME ${SERVE_DIR}

CMD /web-cerver/main.out ${PORT} .

EXPOSE ${PORT}
