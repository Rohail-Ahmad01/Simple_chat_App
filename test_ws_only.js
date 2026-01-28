const io = require('socket.io-client');

console.log('Test: Connecting with websocket only...\n');

const client1 = io('http://localhost:3000', { 
  transports: ['websocket'],
  reconnection: true,
  reconnectionAttempts: 3
});

const client2 = io('http://localhost:3000', { 
  transports: ['websocket'],
  reconnection: true,
  reconnectionAttempts: 3
});

let client1Connected = false;
let client2Connected = false;

client1.on('connect', () => {
  console.log('✓ [Client 1] Connected with ID:', client1.id);
  client1Connected = true;
  client1.emit('join', { username: 'Alice', room: 'general' });
});

client1.on('connect_error', (error) => {
  console.log('✗ [Client 1] Connection error:', error.message);
});

client2.on('connect', () => {
  console.log('✓ [Client 2] Connected with ID:', client2.id);
  client2Connected = true;
  client2.emit('join', { username: 'Bob', room: 'general' });
});

client2.on('connect_error', (error) => {
  console.log('✗ [Client 2] Connection error:', error.message);
});

client1.on('user_list', (data) => {
  console.log('📋 [Client 1] User list:', data.users);
});

client2.on('user_list', (data) => {
  console.log('📋 [Client 2] User list:', data.users);
});

let messagesReceived = 0;

client1.on('new_message', (message) => {
  messagesReceived++;
  console.log('💬 [Client 1] Received message from', message.sender, ':', message.text);
});

client2.on('new_message', (message) => {
  messagesReceived++;
  console.log('💬 [Client 2] Received message from', message.sender, ':', message.text);
});

// Send messages
setTimeout(() => {
  if (client1Connected) {
    console.log('\n📤 [Client 1] Sending: "Hello from Alice"');
    client1.emit('send_message', { text: 'Hello from Alice', room: 'general' });
  }
}, 1500);

setTimeout(() => {
  if (client2Connected) {
    console.log('📤 [Client 2] Sending: "Hello from Bob"');
    client2.emit('send_message', { text: 'Hello from Bob', room: 'general' });
  }
}, 3000);

// Results
setTimeout(() => {
  console.log('\n' + '='.repeat(50));
  console.log('TEST RESULTS:');
  console.log('Client 1 connected:', client1Connected);
  console.log('Client 2 connected:', client2Connected);
  console.log('Messages received:', messagesReceived);
  console.log('Expected: 4 (2 clients × 2 messages each)');
  console.log(messagesReceived === 4 ? '✓ SUCCESS!' : '✗ FAILED');
  console.log('='.repeat(50));
  
  client1.disconnect();
  client2.disconnect();
  process.exit(messagesReceived === 4 ? 0 : 1);
}, 5000);
