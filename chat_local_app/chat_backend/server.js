const express = require('express');
const fs = require('fs');
const cors = require('cors');
const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

const FILE_PATH = './messages.json';

// Inicializa el archivo 
if (!fs.existsSync(FILE_PATH)) {
  fs.writeFileSync(FILE_PATH, '[]');
}

// Obtener mensajes
app.get('/messages', (req, res) => {
  const messages = JSON.parse(fs.readFileSync(FILE_PATH));
  res.json(messages);
});

// Crear mensaje
app.post('/messages', (req, res) => {
  const messages = JSON.parse(fs.readFileSync(FILE_PATH));
  const newMessage = {
    id: Date.now(),
    text: req.body.text,
    isMe: req.body.isMe,
    clientId: req.body.clientId || 'unknown'
  };
  messages.push(newMessage);
  fs.writeFileSync(FILE_PATH, JSON.stringify(messages));
  res.status(201).json(newMessage);
});

// Editar mensaje
app.put('/messages/:id', (req, res) => {
  const messages = JSON.parse(fs.readFileSync(FILE_PATH));
  const index = messages.findIndex(m => m.id == req.params.id);
  if (index !== -1) {
    messages[index].text = req.body.text;
    fs.writeFileSync(FILE_PATH, JSON.stringify(messages));
    res.json(messages[index]);
  } else {
    res.status(404).send('Mensaje no encontrado');
  }
});

// Eliminar mensaje
app.delete('/messages/:id', (req, res) => {
  let messages = JSON.parse(fs.readFileSync(FILE_PATH));
  messages = messages.filter(m => m.id != req.params.id);
  fs.writeFileSync(FILE_PATH, JSON.stringify(messages));
  res.sendStatus(204);
});

app.listen(PORT, () => {
  console.log(`Servidor corriendo en http://localhost:${PORT}`);
});
