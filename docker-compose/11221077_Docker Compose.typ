#set raw(theme: "clarity-dark.tmTheme")

#show raw.where(block: true): it => align(center,block(
  width: 80%,
  fill: rgb("#2C2C3E"),
  inset: 8pt,
  radius: 5pt,
  align(left, text(fill: rgb("#8EB0FF"), it)) 
))

#let code_file(path, lang) = {
  let code_str = read(path)
  raw(code_str, block: true, lang: lang)
}

#heading("Docker Compose\n11221077 - Ilham Al Basith")

#heading("Pengenalan Docker Compose")

Docker Compose adalah alat untuk menjalankan (atau mengorkestrasikan) banyak container dengan suatu konfigurasi. Dengan ini, pembuatan image, container, volume, network, dan semacamnya dapat didefinisikan pada konfigurasi.

Konfigurasi Docker Compose menggunakan file YAML (ekstensi `.yaml` atau `.yml`). File YAML mirip dengan file JSON namun lebih "bersih". Sebelum versi 2, file ini secara default bernama `docker-compose.yaml` atau `docker-compose.yml`. Setelah versi 2, nama default file adalah `compose.yaml` atau `compose.yml` dengan nama sebelumnya masih di-support untuk backward compatibility.

#heading("Versi Konfigurasi")

#code_file("versi-konfigurasi/compose.yml", "yaml")

Sebelum versi 2, konfigurasi compose harus menetapkan field `version` untuk mengetahui skema konfigurasi versi berapa. Setelah versi 2, karena mendukung backward compatibility, field `version` tidaklah relevan dan hanya menjadi field informatif atau metada saja. Sehingga apapun versi ditetapkan pada field `version`, compose akan selalu menggunakan versi konfigurasi terbaru.

#heading("Membuat Container")

#code_file("single-container/compose.yml", "yaml")

Berikut contoh file konfigurasi `compose.yml` sederhana dengan 1 service bernama `nginx-example` dengan nama container `nginx-example` berdasarkan image `nginx:latest`. Untuk membuat container tersebut dengan compose, dapat digunakan command `docker compose create`.

#figure(
  image("single-container/create.png", width: 80%),
)

#heading("Menjalankan Container")

Untuk menjalankan container yang telah dibuat oleh compose, dapat digunakan command `docker compose start`.

#figure(
  image("single-container/start.png", width: 80%),
)

Mungkin terbesit bahwa 2 command ini akan sangat repetitif. Untuk itu, terdapat command shortcut yang membuat *dan* menjalankan sekaligus container pada compose yaitu `docker compose up`. Secara default, `up` akan "menempel" pada shell yang dimana jika dikeluarkan, semua container yang dijalankan juga akan mati. Maka dari itu, dapat ditambahkan flag `--detach` atau `-d`.

#figure(
  image("single-container/up.png", width: 80%),
)

#heading("Melihat Container")

Untuk melihat container yang telah dibuat/dijalankan dengan compose, dapat digunakan command manual seperti `docker container ls`. Namun, command tersebut akan menampilkan semua container yang ada pada host, bukan yang khusus pada compose yang telah dijalankan tadi. Untuk itu, compose memiliki command khusus yaitu `docker compose ps`.

#figure(
  image("single-container/ps.png", width: 80%),
)

#heading("Menghentikan Container")

Untuk menghentikan container yang telah dijalankan dengan compose, dapat digunakan command `docker compose stop`. Perlu diingat bahwa `stop` tidak akan menghapus container.

#figure(
  image("single-container/stop.png", width: 80%),
)

#heading("Menghapus Container")

Untuk menghapus container yang telah dijalankan dengan compose, dapat digunakan command `docker compose down`. Sebenarnya, command ini mirip seperti `up` yang dimana ini akan menghentikan *dan* menghapus container.

#figure(
  image("single-container/down.png", width: 80%),
)

#heading("Melihat Project Compose")

Nama project compose akan diambil berdasarkan nama direktori dimana file konfigurasi compose berada. Untuk melihat project compose apa saja yang telah dibuat/dijalankan, gunakan command `docker compose ls`.

#figure(
  image("single-container/ls.png", width: 80%),
)

#heading("Service")

#code_file("multi-service/compose.yml", "yaml")

Pada compose, container terdapat dalam field `services` yang dimana memungkinkan untuk ditetapkan lebih dari 1 service. Pada contoh konfigurasi di atas, terdapat 2 service: `nginx-example` dan `redis-example` yang masing-masing berdasarkan image `nginx:latest` dan `redis:latest`.

#figure(
  image("multi-service/up.png", width: 80%),
)

Dapat terlihat bahwa telah berjalan 2 container.

#heading("Comments")

#code_file("comments/compose.yml", "yaml")

Karena format `yaml` support inline comment dengan memulainya menggunakan karakter `#`, otomatis konfigurasi compose juga akan support itu.

#figure(
  image("comments/up.png", width: 80%),
)

Dapat terlihat bahwa tetap berjalan normal.

#heading("Port")

#code_file("port/compose.yml", "yaml")

Berikut contoh file konfigurasi compose yang menetapkan port publishing. Port publishing didefinisikan pada field `ports` pada setiap service. Terdapat 2 syntax untuk menetapkan port: *short syntax* dan *long syntax*. Pada contoh di atas service `redis-example`, mem-publish port `6379` ke `6380` menggunakan short syntax dengan format `[HOSTPORT:]CONTAINERPORT[/PROTOCOL]`. Sedangkan `nginx-example`, mem-publish port `80` ke `8080` menggunakan long syntax yang dimana memiliki field: `protocol` (`tcp` atau `udp`), `published` (port pada host), `target` (port pada container), dan `mode` (hanya berpengaruh untuk Docker Swarm, dapat berupa `host` untuk publish port untuk setiap node Swarm, atau dapat berupa `ingress` agar dapat dilakukan load balancing).

#figure(
  image("port/up-ps.png", width: 80%),
)

Dapat terlihat pada output `ps` bahwa port ter-publish dengan benar.

#heading("Environment Variable")

#code_file("env/compose.yml", "yaml")

Berikut contoh file konfigurasi compose yang menetapkan environment variable pada container. Environment variabel ditetapkan pada field `environment` di setiap service. Pada contoh di atas, ditambahkan env `REDIS_ARGS` untuk container `redis-example` berbasis image `redis:latest`. Env `REDIS_ARGS` digunakan untuk menetapkan flag ke redis server, pada kasus ini port diubah menjadi `6380`. Sehingga pada port publishing, container port juga harus disesuaikan.

#figure(
  image("env/up-ps.png", width: 80%),
)

#heading("Bind Mount")

#code_file("bind/compose.yml", "yaml")

Berikut contoh file konfigurasi compose yang menetapkan bind mount pada 2 container `mariadb`. Bind mount ditetapkan pada field `volumes` di setiap service. 

Container `mariadb1` mendefinisikan bind mount dengan `./data-mariadb1` sebagai direktori source pada host dan `/var/lib/mysql` sebagai direktori target pada container. Untuk container `mariadb2` juga mirip namun direktori source nya adalah `./data-mariadb2`. Pada contoh di atas, digunakan *short syntax* pada `mariadb1` dan *long syntax* untuk `mariadb2`. 

Short syntax memiliki format `HOST_PATH:CONTAINER_PATH[:ACCESS_MODE]` dimana `ACCESS_MODE` adalah nilai comma-separated yang dapat berupa `rw` (read and write), `ro` (read-only), 'z' (shared), dan `Z` (private dan unshared). Long syntax memiliki 4 field dasar: field `type` yang dapat berupa `volume`, `bind`, `tmpfs`, `image`, `npipe`, atau `cluster` (dalam kasus ini, pilih `bind` untuk bind mount), field `source` untuk direktori source pada host, field `target` untuk direktori target pada container, dan field `read_only` yang dapat bernilai `true` atau `false`.

#figure(
  image("bind/up-tree.png", width: 80%),
)

#heading("Volume")

#code_file("volume/compose.yml", "yaml")

Berikut contoh file konfigurasi compose yang membuat dan menetapkan volume pada 2 container `mariadb`. Volume dibuat pada field `volumes` di bagian top-level. Konfigurasi compose dapat berisi hanya field `volumes` secara standalone tanpa mengisi `services`. Untuk menetapkan volume yang dibuat ke service, tetapkan field `volumes` pada service tersebut.

Pada contoh akan dibuat dua volume: `mariadb1-data` dan `mariadb2-data`. Masing-masing volume ini akan ditetapkan ke masing-masing container `mariadb1` dan `mariadb2`. Container `mariadb1` mendefinisikan volume mount dengan volume bernama `mariadb1-data` dan `/var/lib/mysql` sebagai direktori target pada container. Untuk container `mariadb2` juga mirip namun menggunakan volume bernama `mariadb2-data`. Pada contoh di atas, digunakan *short syntax* pada `mariadb1` dan *long syntax* untuk `mariadb2`. Short syntax dan long syntax memiliki format yang hampir sama seperti bind mount. Perbedaannya terletak pada direktori source pada host yang diganti menjadi nama volume.

#figure(
  image("volume/up-vls.png", width: 80%),
)

Perlu diperhatikan bahwa `docker compose down` tidak akan menghapus volume untuk menghindari ketidaksengajaan penghapusan data. Untuk menghapus volume tetap harus menggunakan command `docker volume rm` seperti biasa.

#heading("Network")

#code_file("default-network/compose.yml", "yaml")

Secara default, setiap project compose akan membuat default network yang bernama `<namaproject>_default`. Misal dijalankan compose dengan contoh konfigurasi di atas.

#figure(
  image("default-network/up.png", width: 80%),
)

#figure(
  image("default-network/inspect.png", width: 80%),
)

Dapat terlihat pada `up` dan `inspect` bahwa setelah compose dengan nama project `default-network` dibuat, akan dibuat network dengan nama `default-network_default`. Lalu, bagaimana cara mengatur network sendiri?

#code_file("network/compose.yml", "yaml")

Berikut contoh file konfigurasi compose yang membuat dan menetapkan network pada container `mariadb-example`. Network dibuat pada field `networks` di bagian top-level. Layaknya `volumes`, konfigurasi compose dapat berisi hanya field `networks` secara standalone tanpa mengisi `services` ataupun field top-level lain. Untuk menetapkan network yang dibuat ke service, tetapkan field `networks` pada service tersebut.

Pada contoh di atas, akan dibuat network bernama `network_network` dengan driver `bridge`. Network tersebut ditetapkan pada `mariadb-example` di field `networks`.

#figure(
  image("network/up.png", width: 80%),
)

#figure(
  image("network/inspect.png", width: 80%),
)

#heading("Depends On")

#code_file("depends-on/compose.yml", "yaml")

Berikut contoh file konfigurasi compose yang menetapkan `depends_on` untuk 1 dari 2 service. Seperti namanya, `depends_on` menetapkan ketergantungan jalannya suatu service terhadap jalannya beberapa service. Pada contoh, service `adminer` tidak akan jalan jika service `mariadb-example` belum jalan.

#figure(
  image("depends-on/up.png", width: 80%),
)

#figure(
  image("depends-on/login.png", width: 80%),
)

#figure(
  image("depends-on/logged.png", width: 80%),
)

Dapat terlihat bahwa `adminer` telah berjalan dengan benar karena `mariadb-example` juga telah berjalan.

#heading("Restart")

#code_file("restart/compose.yml", "yaml")

Berikut contoh file konfigurasi compose sebelumnya yang dimodifikasi agar menetapkan `restart`. Field `restart` digunakan untuk menetapkan kapan suatu container akan `restart`. Field `restart` dapat berupa `no` (default, tidak akan restart), `always` (selalu restart saat berhenti, tapi saat dihentikan manual, hanya akan restart saat daemon docker restart), `on-failure` (restart saat exit code error), `on-failure:<max-retries>` (restart exit code error dengan maksimum restart), dan `unless-stopped` (selalu restart saat berhenti, kecuali dihentikan manual). Pada contoh di atas, ditetapkan restart `always` pada kedua container.

#figure(
  image("restart/up-events.png", width: 80%),
)

Dapat terlihat bahwa meskipun `always`, `mariadb-example` tidak akan restart saat dihentikan secara manual menggunakan `docker compose setup`, kecuali saat daemon restart.

#heading("Resource Limit")

#code_file("resource-limit/compose.yml", "yaml")

Berikut contoh file konfigurasi yang menetapkan resource limit pada sebuah web server sederhana. Resource yang dapat di-limit adalah CPU dan memory. Resource limit ditetapkan pada field `resources` dalam field `deploy` di setiap service. Terdapat dua field lagi: `reservations` yaitu alokasi resource di awal container berjalan, dan `limits` yaitu maksimum resource untuk container. Pada field `reservations` dan `limits` inilah, dapat ditetapkan field `cpus` dan `memory`. Pada contoh konfigurasi, ditetapkan resource awal CPU `"0.25"` dan memory `50M` serta maksimum resource CPU `"0.5"` dan memory `100M`.

#figure(
  image("resource-limit/up.png", width: 80%),
)

#figure(
  image("resource-limit/stats.png", width: 80%),
)

Dapat terlihat bahwa alokasi resource awal dan maksimum resource sudah benar.

#heading("Dockerfile")

#code_file("dockerfile/compose.yml", "yaml")

Compose juga dapat memanfaatkan Dockerfile untuk image container-nya. Informasi Dockerfile dapat ditetapkan pada field `build` di setiap service. Contoh di atas menetapkan Dockerfile dalam direktori `./app`.

#figure(
  image("dockerfile/project.png", width: 80%),
)

Berikut isi dari project beserta Dockerfile nya. Project merupakan echo server dalam bahasa PHP.

#figure(
  image("dockerfile/up-curl.png", width: 80%),
)

Dapat terlihat bahwa echo server berjalan dengan benar.

Untuk menghapus image yang telah dibuat compose, harus dihapus secara manual dengan `docker image rm`.

Selain itu, perlu diperhatikan bahwa untuk menggunakan versi terbaru dari image, container harus dibuat ulang.

#heading("Healthcheck")

#code_file("healthcheck/compose.yml", "yaml")

Telah dilakukan modifikasi pada contoh sebelumnya. Untuk menetapkan healthcheck, isi field `healthcheck`. Field `healthcheck` dapat berisi 5 field: `test` (command untuk melakukan healthcheck), `interval` (interval healthcheck), `timeout` (timeout healthceck), `retries` (jumlah retry ketika gagal), dan `start_period` (waktu mulai healthcheck). Selain itu, healtcheck yang ada pada image (dockerfile) dapat dimatikan dengan `disable: true`.

#figure(
  image("healthcheck/project-modified.png", width: 80%),
)

Berikut file tambahan untuk healthcheck pada project.

#figure(
  image("healthcheck/up-ls.png", width: 80%),
)

Dapat terlihat bahwa project dan healtcheck berjalan dengan benar yaitu status `(healthy)`.

#heading("Extend Compose")

#code_file("extend/compose.yml", "yaml")

Flag `-f namafile.yml` dapat digunakan untuk menetapkan konfigurasi compose yang tidak mengikuti konvensi (`compose.yml`). Namun, jika dispesifikasikan lebih dari satu flag tersebut, efeknya adalah konfigurasi akan di-merge/di-extend. Use case nya adalah konfigurasi yang berbeda antara development dan production.

Telah dilakukan modifikasi pada contoh sebelumnya, yaitu menambahkan environment `MODE` dengan default `local` pada konfigurasi compose utama.

#figure(
  image("extend/project-env.png", width: 80%),
)

File echo server utama juga dilakukan modifikasi untuk menambahkan konteks env `MODE` pada response.

#code_file("extend/dev.yml", "yaml")

#code_file("extend/prod.yml", "yaml")

Telah dibuat dua konfigurasi compose untuk development dan production yang isinya mengubah env `MODE` masing-masing menjadi `dev` dan `prod`.

#figure(
  image("extend/dev.png", width: 80%),
)

#figure(
  image("extend/prod.png", width: 80%),
)

Dapat terlihat bahwa konfigurasi berhasil di-extend sesuai dengan flag dan env yang diatur.
