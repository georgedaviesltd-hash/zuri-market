#!/bin/bash
echo "Creating project directories..."
mkdir -p backend frontend terraform k8s

echo "Creating backend files..."
cat << 'EOF' > backend/package.json
{
  "name": "zuri-market-backend",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "node server.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "dotenv": "^16.3.1"
  }
}
EOF

cat << 'EOF' > backend/server.js
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.get('/api/health', (req, res) => {
  res.json({ success: true, status: "healthy", service: "zuri-market-backend" });
});

app.listen(PORT, () => {
  console.log(`Backend server running on port ${PORT}`);
});
EOF

cat << 'EOF' > backend/.env.example
PORT=3000
EOF

echo "Creating frontend files..."
cat << 'EOF' > frontend/package.json
{
  "name": "zuri-market-frontend",
  "version": "1.0.0",
  "scripts": {
    "dev": "echo 'Frontend development server simulated successfully'"
  }
}
EOF

cat << 'EOF' > frontend/.env.example
VITE_API_URL=http://localhost:3000
EOF

echo "Project generation complete!"
