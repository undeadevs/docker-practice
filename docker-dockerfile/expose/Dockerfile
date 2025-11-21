FROM gcc:latest

ADD https://github.com/undeadevs/web-cerver.git web-cerver

RUN gcc -o ./web-cerver/main.out ./web-cerver/main.c

COPY public public

CMD ./web-cerver/main.out ./public

EXPOSE 3000
