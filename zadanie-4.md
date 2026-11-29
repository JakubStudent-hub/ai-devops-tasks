W środowiskach produkcyjnych wysokie zużycie pamięci przez kontener to jeden z najczęstszych incydentów — i jednocześnie miejsce, w którym najłatwiej o błędną diagnozę. Zanim zaczniesz ciąć limity lub restartować usługi, musisz oddzielić realny wyciek pamięci aplikacji od zwykłego buforowania plików przez jądro Linuxa.

Oddziel faktyczne zużycie (RSS) od Page Cache i sprawdź historię OOM
Standardowe docker stats potrafi wprowadzać w błąd, ponieważ w zależności od wersji sterownika cgroups wlicza pamięć podręczną systemu plików (Page Cache), którą kernel w razie potrzeby natychmiast zwalnia bez zabijania kontenera. Sprawdź rzeczywiste zużycie procesów oraz zweryfikuj, czy kontener nie był już wcześniej ubijany przez mechanizm OOM Killer (Exit Code 137):

Bash
# Szybki podgląd aktualnego zużycia
docker stats --no-stream

# Sprawdzenie, czy kontener został wcześniej zabity przez brak pamięci
docker inspect <nazwa_kontenera> --format 'OOMKilled={{.State.OOMKilled}} ExitCode={{.State.ExitCode}}'

# Podgląd szczegółowych statystyk pamięci bezpośrednio z cgroups v2 (anon = realna pamięć aplikacji)
docker exec <nazwa_kontenera> grep -E "^(anon|file) " /sys/fs/cgroup/memory.stat
Weryfikacja: Wiesz, czy problemem jest faktyczna pamięć procesów (anon), czy jedynie bezpieczny cache dyskowy (file), oraz czy kontener zaliczył wcześniej awarię OOMKilled=true.

Namierz konkretny proces i wyklucz problem procesów zombie (PID 1)
Wejdź w listę procesów kontenera i sprawdź parametr RSS (Resident Set Size). Częstym błędem w obrazach opartych na powłoce lub skryptach startowych jest uruchamianie aplikacji bezpośrednio jako PID 1 bez procesu init — prowadzi to do gromadzenia się procesów zombie, które z czasem blokują pamięć i deskryptory:

Bash
docker top <nazwa_kontenera> -eo pid,ppid,rss,vsz,comm
Weryfikacja: Masz zidentyfikowany konkretny proces odpowiedzialny za wzrost RSS oraz potwierdzenie, że w kontenerze nie mnożą się martwe procesy potomne (defunct).

Zabezpiecz serwer twardymi limitami Cgroups i wyłącz Swap
Kontener bez limitów może doprowadzić do uruchomienia systemowego OOM Killera na poziomie całego hosta i ubić kluczowe demony (dockerd, kubelet, sshd). Ustaw twardy limit pamięci, zrównaj go z limitem swapu (aby wyłączyć wolną wymianę na dysk i wymusić przewidywalne zachowanie) oraz dodaj flagę --init:

Bash
docker run -d --init --memory="1g" --memory-swap="1g" --memory-reservation="768m" <nazwa_obrazu>
W przypadku docker-compose.yml zdefiniuj te ograniczenia na poziomie usługi:

YAML
services:
  app:
    image: <nazwa_obrazu>
    init: true
    mem_limit: 1g
    memswap_limit: 1g
    mem_reservation: 768m
Weryfikacja: Polecenie docker inspect <nazwa_kontenera> --format '{{.HostConfig.Memory}}' zwraca ustawioną wartość w bajtach, a pojedynczy kontener nie jest w stanie zdestabilizować całego serwera.

Dostosuj limity pamięci samej maszyny wirtualnej lub środowiska uruchomieniowego
Wiele środowisk uruchomieniowych czyta dostępną pamięć z /proc/meminfo (widząc cały RAM serwera), zamiast z limitów cgroups kontenera. Zawsze ustawiaj limit pamięci aplikacji na poziomie 75–80% limitu kontenera, zostawiając bufor na narzut systemu operacyjnego, wątki i biblioteki natywne:

JVM (Java / Kotlin): dodaj flagę -XX:MaxRAMPercentage=75.0 (pamiętaj, że sterta to nie wszystko — dochodzi jeszcze Metaspace i stosy wątków).

Node.js: ustaw zmienną NODE_OPTIONS="--max-old-space-size=768" (dla kontenera 1 GB).

Go: ustaw GOMEMLIMIT=800MiB, co zmusi Garbage Collector do agresywniejszego czyszczenia pamięci przed osiągnięciem limitu cgroups.

Python (Gunicorn / Celery): włącz cykliczne przeładowywanie workerów (--max-requests 1000 --max-requests-jitter 100), aby przeciwdziałać długofalowej fragmentacji pamięci.Weryfikacja: Zużycie pamięci w monitoringu układa się w regularny wykres „piły” (rośnie pod obciążeniem i spada po cyklu GC), nie przekraczając 85% przyznanego limitu.

Wykonaj zrzut pamięci (Heap Dump) przed restartem i odchudź obraz
Jeśli wykres RSS rośnie monotonicznie nawet przy zerowym ruchu użytkowników, masz do czynienia z wyciekiem pamięci w kodzie (np. niezamykane połączenia HTTP/DB, rosnący lokalny cache w zmiennych globalnych). Zanim zrestartujesz kontener, wygeneruj zrzut pamięci do analizy (np. sygnał SIGUSR2 z flagą --heapsnapshot-signal w Node.js, jmap w Javie lub endpoint pprof w Go) i upewnij się, że używasz wieloetapowego budowania (multi-stage build) na bazie lekkich obrazów (-slim lub distroless).Weryfikacja: Analiza zrzutu sterty wskazuje konkretny obiekt przetrzymujący referencje w pamięci, a po wdrożeniu poprawki bazowe zużycie RAM po ustaniu ruchu wraca do poziomu startowego.