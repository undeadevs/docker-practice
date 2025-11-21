FROM gcc:latest

ENV PORT=80
ENV SERVE_DIR=public

ADD https://github.com/undeadevs/web-cerver.git web-cerver

RUN gcc -o ./web-cerver/main.out ./web-cerver/main.c

COPY ${SERVE_DIR} ${SERVE_DIR}

VOLUME ${SERVE_DIR}

CMD ./web-cerver/main.out ${PORT} ${SERVE_DIR}

EXPOSE ${PORT}
