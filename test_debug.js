const { io } = require('socket.io-client');
const debug = require('debug');

// Enable debug logging
debug.enable('socket.io-client:socket,socket.io-client:manager');

console.log('Attempting connection to http://localhost:3000\n');

const socket = io('http://localhost:3000', {
  reconnection: true,
  reconnectionDelay: 1000,
  reconnectionAttempts: 5,
  transports: ['websocket', 'polling'],
  extraHeaders: {
    'Custom-Header': 'test'
  }
});

socket.on('connect', () => {
  console.log('\n✓✓✓ CONNECTED! Socket ID:', socket.id);
  console.log('Transport:', socket.io.engine.transport.name);
  
  socket.emit('join', { username: 'TestUser', room: 'general' });
});

socket.on('disconnect', (reason) => {
  console.log('Disconnected:', reason);
});

socket.on('error', (error) => {
  console.log('Socket error:', error);
});

socket.on('connect_error', (error) => {
  console.log('❌ Connection error:', error.message);
  console.log('Retrying...');
});

socket.on('user_list', (data) => {
  console.log('User list:', data.users);
});

socket.on('user_joined', (data) => {
  console.log('User joined:', data.username);
});

socket.on('room_history', (messages) => {
  console.log('Received room history with', messages.length, 'messages');
});

setTimeout(() => {
  if (socket.connected) {
    console.log('\nSending test message...');
    socket.emit('send_message', { text: 'Test message', room: 'general' });
  } else {
    console.log('\n❌ Socket still not connected after 3 seconds');
  }
}, 3000);

setTimeout(() => {
  socket.disconnect();
  process.exit(0);
}, 6000);
