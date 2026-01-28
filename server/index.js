const express = require('express');
const http = require('http');
const { Server } = require('socket.io');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: '*' },
  transports: ['websocket', 'polling'],
  // increase timeouts to be more tolerant of mobile emulator/network delays
  pingInterval: 25000,
  pingTimeout: 60000,
});

// In-memory store for rooms: messages and users
const rooms = {};

// Health check endpoint
app.get('/', (req, res) => {
  res.send('Socket.IO Chat Server is running');
});

io.on('connection', (socket) => {
  console.log('[CONNECTION] Client connected:', socket.id);

  socket.on('join', ({ username, room }) => {
    console.log(`[JOIN] User "${username}" joining room "${room}"`);
    
    socket.join(room);
    socket.data.username = username;
    socket.data.room = room;

    if (!rooms[room]) {
      rooms[room] = { users: new Map(), messages: [] };
    }

    rooms[room].users.set(socket.id, username);
    console.log(`[JOIN] Room "${room}" now has ${rooms[room].users.size} users: ${Array.from(rooms[room].users.values()).join(', ')}`);

    // Broadcast user list to all in room
    const userList = Array.from(rooms[room].users.values());
    io.to(room).emit('user_list', { room, users: userList });
    io.to(room).emit('user_joined', { username });

    // Send history to new user
    socket.emit('room_history', rooms[room].messages);
  });

  socket.on('send_message', (data) => {
    const room = socket.data.room;
    const username = socket.data.username || 'Unknown';
    
    if (!room) {
      console.log('[SEND_MESSAGE] ERROR: No room for socket', socket.id);
      return;
    }

    const message = {
      id: `${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
      text: data.text,
      sender: username,
      senderId: socket.id,
      timestamp: Date.now(),
      room
    };

    console.log(`[SEND_MESSAGE] "${username}" in "${room}": ${data.text}`);

    rooms[room].messages.push(message);
    io.to(room).emit('new_message', message);
    console.log(`[SEND_MESSAGE] Broadcast to room "${room}"`);
  });

  socket.on('error', (err) => {
    console.error('[SOCKET ERROR]', socket.id, err);
  });

  socket.on('disconnect', (reason) => {
    const room = socket.data.room;
    const username = socket.data.username;
    console.log(`[DISCONNECT] User "${username}" from room "${room}"; reason: ${reason}`);
    
    if (room && rooms[room]) {
      rooms[room].users.delete(socket.id);
      io.to(room).emit('user_list', { room, users: Array.from(rooms[room].users.values()) });
    }
  });
});

const PORT = 3000;
server.listen(PORT, () => {
  console.log(`\n✓ Socket.IO server running on http://localhost:${PORT}\n`);
});

server.on('error', (err) => {
  console.error('Server error:', err);
  process.exit(1);
});
