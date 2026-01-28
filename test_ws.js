const io = require('socket.io-client');

console.log('Test 1: WebSocket only connection...\n');

const client = io('http://localhost:3000', {
  transports: ['websocket'],
  reconnectionDelay: 1000,
  reconnectionAttempts: 3
});

client.on('connect', () => {
  console.log('✓ Connected!');
  console.log('Attempting to join room...');
  
  client.emit('join', { username: 'TestUser', room: 'test-room' });
});

client.on('connect_error', (error) => {
  console.log('✗ Connection error:', error.message || error);
});

client.on('user_list', (data) => {
  console.log('✓ Received user_list:', data);
});

client.on('room_history', (data) => {
  console.log('✓ Received room_history:', data);
  console.log('\nAttempting to send message...');
  
  client.emit('send_message', { text: 'Hello World!' });
});

client.on('new_message', (data) => {
  console.log('✓ Received new_message:', data);
  client.disconnect();
  process.exit(0);
});

setTimeout(() => {
  console.log('✗ Connection timeout');
  client.disconnect();
  process.exit(1);
}, 5000);
