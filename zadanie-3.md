# 1. Obraz bazowy – lekka wersja oficjalnego obrazu Node.js (wersja LTS)
FROM node:26-slim

# 2. Katalog roboczy wewnątrz kontenera
WORKDIR /app

# 3. Skopiowanie plików z listą zależności (pozwala Dockerowi cachować instalację)
COPY package*.json ./

# 4. Instalacja paczek potrzebnych do działania aplikacji
RUN npm ci --omit=dev

# 5. Skopiowanie reszty plików aplikacji do kontenera
COPY . .

# 6. Uruchamianie aplikacji jako zwykły użytkownik zamiast root (bezpieczeństwo)
USER node

# 7. Port, na którym działa serwer wewnątrz kontenera
EXPOSE 3000

# 8. Komenda startująca aplikację
CMD ["node", "index.js"]
FROM node:18

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm install

COPY . .

EXPOSE 3000

CMD ["npm", "start"]
git add zadanie-3.md
git commit -m "Zadanie 3: Podstawowe formatowanie promptu"
git push