+----------------+       HTTP / HTTPS        +--------------------+        SQL / TCP        +---------------+
|                | ------------------------> |                    | ------------------------> |               |
|     Klient     |                           |  Serwer aplikacji  |                           |  Baza danych  |
| (Przegladarka) | <------------------------ |    (Backend API)   | <------------------------ | (PostgreSQL)  |
|                |        JSON / HTML        |                    |          Wyniki           |               |
+----------------+                           +--------------------+                           +---------------+


+----------------------+                         +------------------------+                         +----------------------+
|        KLIENT        |  1. Żądanie (Request)   |    SERWER APLIKACJI    |  2. Zapytanie (Query)   |     BAZA DANYCH      |
|    (Przeglądarka)    |  HTTP/HTTPS (JSON)      |     (Backend API)      |  SQL / TCP (np. SELECT) |  (np. PostgreSQL)    |
|----------------------| ----------------------> |------------------------| ----------------------> |----------------------|
| - Wysyła żądania     | <---------------------- | - Logika biznesowa     | <---------------------- | - Trwały zapis       |
| - Wyświetla widok UI |  4. Odpowiedź (Response)| - Autoryzacja          |  3. Wynik (Result Set)  | - Indeksowanie       |
| - Trzyma sesję/token |  Status + JSON / HTML   | - Walidacja danych     |  Rekordy / Potwierdz.   | - Transakcje (ACID)  |
+----------------------+                         +------------------------+                         +----------------------+