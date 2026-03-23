# 🍽️ Silver Spoon — Setup Guide

## Project Structure

```
silverspoon/
├── index.html          ← Homepage
├── mainmenu.html       ← Menu + ordering
├── reservation.html    ← Table booking
├── contact.html        ← Contact form
├── style.css           ← All styles
└── backend/
    ├── server.js       ← Express API server
    ├── database.sql    ← MySQL tables + seed data
    ├── package.json    ← Node dependencies
    └── .env.example    ← Config template
```

---

## Step 1 — Install MySQL

Download MySQL Community from https://dev.mysql.com/downloads/mysql/
Or use XAMPP (includes MySQL + phpMyAdmin): https://www.apachefriends.org/

---

## Step 2 — Create the Database

Open MySQL Workbench or run in terminal:
```bash
mysql -u root -p < backend/database.sql
```
This creates all tables and fills the menu with your existing 40 items.

---

## Step 3 — Configure Environment

```bash
cd backend
cp .env.example .env
```
Edit `.env` and set your MySQL password:
```
DB_PASSWORD=your_actual_password
```

---

## Step 4 — Install Node.js Dependencies

```bash
cd backend
npm install
```

---

## Step 5 — Start the Server

```bash
npm run dev     # Development (auto-restarts on changes)
# or
npm start       # Production
```

You should see:
```
✅ Database connected successfully
🍽️  Silver Spoon server running at http://localhost:3000
```

---

## Step 6 — Open the Website

Open `index.html` in your browser — OR go to:
```
http://localhost:3000
```

---

## API Endpoints

| Method | URL                    | Description              |
|--------|------------------------|--------------------------|
| GET    | /api/menu              | Get all menu items       |
| GET    | /api/menu/:category    | Get items by category    |
| POST   | /api/menu              | Add menu item (admin)    |
| POST   | /api/reservations      | Make a reservation       |
| GET    | /api/reservations      | All reservations (admin) |
| POST   | /api/orders            | Place an order           |
| GET    | /api/orders            | All orders (admin)       |
| POST   | /api/contact           | Send contact message     |
| GET    | /api/contact           | All messages (admin)     |

---

## Troubleshooting

**"Access denied for user 'root'"**
→ Make sure your DB_PASSWORD in .env matches your MySQL password.

**"Unknown database 'silverspoon'"**
→ Run `database.sql` first (Step 2).

**Frontend shows "Order placed" but nothing saves**
→ The server isn't running. Start it with `npm run dev` (Step 5).

**Port 3000 already in use**
→ Change `PORT=3001` in your `.env` file, and update the fetch URLs in the HTML files.
