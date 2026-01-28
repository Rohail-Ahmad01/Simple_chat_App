const io = require('socket.io-client');

console.log('Attempting to connect to http://localhost:3000...');

// Create two test clients - use polling since websocket might not work in this environment
const client1 = io('http://localhost:3000', { 
  reconnection: true,
  reconnectionDelay: 1000,
  reconnectionDelayMax: 5000,
  reconnectionAttempts: 5,
  transports: ['polling', 'websocket']
});

const client2 = io('http://localhost:3000', { 
  reconnection: true,
  reconnectionDelay: 1000,
  reconnectionDelayMax: 5000,
  reconnectionAttempts: 5,
  transports: ['polling', 'websocket']
});

client1.on('connect', () => {
  console.log('[Client 1] Connected to server with socket id:', client1.id);
  
  // Join room
  client1.emit('join', { username: 'Alice', room: 'general' });
});

client1.on('connect_error', (error) => {
  console.log('[Client 1] Connection error:', error.message);
});

client2.on('connect', () => {
  console.log('[Client 2] Connected to server with socket id:', client2.id);
  
  // Join same room
  client2.emit('join', { username: 'Bob', room: 'general' });
});

client2.on('connect_error', (error) => {
  console.log('[Client 2] Connection error:', error.message);
});

client1.on('new_message', (message) => {
  console.log('[Client 1] Received message:', message);
});

client2.on('new_message', (message) => {
  console.log('[Client 2] Received message:', message);
});

client1.on('user_list', (data) => {
  console.log('[Client 1] User list updated:', data.users);
});

client2.on('user_list', (data) => {
  console.log('[Client 2] User list updated:', data.users);
});

// Send a message from client1 after 2 seconds
setTimeout(() => {
  console.log('[Client 1] Sending message...');
  client1.emit('send_message', { text: 'Hello from Alice', room: 'general' });
}, 2000);

// Send a message from client2 after 4 seconds
setTimeout(() => {
  console.log('[Client 2] Sending message...');
  client2.emit('send_message', { text: 'Hello from Bob', room: 'general' });
}, 4000);

// Exit after 6 seconds
setTimeout(() => {
  console.log('Test completed');
  client1.disconnect();
  client2.disconnect();
  process.exit(0);
}, 6000);
