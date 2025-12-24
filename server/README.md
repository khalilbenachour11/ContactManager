# ContactManager Server (Node + Express + PostgreSQL)

## Setup
1) Copier `env.example` en `.env` et ajuster `DATABASE_URL`, `PORT`, `CORS_ORIGINS`.
2) Installer les dépendances :
```
cd server
npm install
```
3) Créer la base et les tables :
```
psql "$env:DATABASE_URL" -f schema.sql   # PowerShell
# ou
psql $DATABASE_URL -f schema.sql         # macOS/Linux
```
4) Lancer le serveur :
```
npm run dev    # avec nodemon
# ou
npm start
```

## Routes principales
- `GET /health`
- `GET /api/contacts?userId=:userId`
- `GET /api/contacts/:id`
- `POST /api/contacts` `{ name, phone, email?, imageUrl?, userId? }`
- `PUT /api/contacts/:id` mêmes champs que POST
- `DELETE /api/contacts/:id`

`userId` est optionnel pour filtrer par utilisateur si vous avez déjà un système d'auth côté app.


