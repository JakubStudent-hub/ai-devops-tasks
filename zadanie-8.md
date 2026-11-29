Komunikat bind: address already in use na adresie 0.0.0.0:3000 oznacza konflikt portów: port 3000 na Twoim komputerze (hoście) jest już zajęty przez inny program lub inny działający kontener Docker.

Rozbijając komunikat na poszczególne części:

Cannot start service app – Docker Compose nie zdołał uruchomić kontenera zdefiniowanego jako usługa app.

driver failed programming external connectivity – silnik sieciowy Dockera próbował przekierować ruch z zewnątrz do wnętrza kontenera (adres 172.18.0.2), ale napotkał blokadę.

Error starting userland proxy: listen tcp4 0.0.0.0:3000: bind: address already in use – proces pośredniczący Dockera chciał nasłuchiwać na porcie 3000 wszystkich interfejsów sieciowych (0.0.0.0), jednak system operacyjny odmówił, ponieważ w danym momencie tylko jedna aplikacja może korzystać z konkretnego portu.

Jak go rozwiązać?
Aby uruchomić usługę app, musisz zwolnić port 3000 albo przypisać kontenerowi inny wolny port na hoście.

Sprawdź i zatrzymaj inny kontener Docker korzystający z portu 3000
Najczęstszą przyczyną jest stary kontener działający w tle. Wyświetl listę aktywnych kontenerów i sprawdź kolumnę PORTS:

Bash
docker ps
Jeśli zobaczysz wpis 0.0.0.0:3000->3000/tcp, zatrzymaj ten kontener (lub zamknij cały poprzedni stos Compose poleceniem docker compose down):

Bash
docker stop <nazwa_lub_ID_kontenera>
Weryfikacja: Ponowne uruchomienie docker ps nie pokazuje żadnego kontenera zajmującego port 3000.

Zakończ lokalny proces działający poza Dockerem
Jeśli żaden kontener nie używa portu 3000, sprawdź w terminalu (Linux / Codespaces), czy portu nie blokuje np. lokalny serwer Node.js uruchomiony ręcznie:

Bash
ss -tulpn | grep :3000
Odczytaj numer identyfikacyjny procesu (pid=...) z wyniku i zakończ go:

Bash
kill -9 <numer_PID>
Weryfikacja: Ponowne wpisanie ss -tulpn | grep :3000 nie zwraca żadnego wyniku, co potwierdza zwolnienie portu.

Uruchom ponownie usługę app
Gdy port 3000 jest już wolny, uruchom kontener ponownie:

Bash
docker compose up -d
Weryfikacja: Polecenie kończy się komunikatem Started bez błędu bind: address already in use, a kontener widnieje jako Up na liście docker ps.

Alternatywnie: zmień port zewnętrzny w docker-compose.yml
Jeśli aplikacja na porcie 3000 musi pozostać uruchomiona, otwórz plik docker-compose.yml i zmień mapowanie portów dla usługi app z "3000:3000" na inny wolny port (lewa strona to port Twojego komputera, prawa to port wewnątrz kontenera):

YAML
services:
  app:
    ports:
      - "3001:3000"
Weryfikacja: Po uruchomieniu docker compose up -d aplikacja startuje bez błędu i odpowiada pod adresem http://localhost:3001.