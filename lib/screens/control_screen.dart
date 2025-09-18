import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  String _desktopUrl = 'http://192.168.10.3:3000';
  bool _isConnected = false;
  String _connectionStatus = 'Checking connection...';
  bool _isMouseMoving = false;
  double _mouseSensitivity = 4.0; // Default sensitivity

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    setState(() {
      _connectionStatus = 'Connecting...';
    });
    
    try {
      final response = await http.get(
        Uri.parse('$_desktopUrl/status'),
        headers: {
          'Connection': 'keep-alive',
          'User-Agent': 'CruiseControl/1.0',
        },
      ).timeout(const Duration(seconds: 5)); // Reduced timeout
      
      if (response.statusCode == 200) {
        setState(() {
          _isConnected = true;
          _connectionStatus = 'Connected to desktop';
        });
        print('✅ Connected to desktop server');
      } else {
        setState(() {
          _isConnected = false;
          _connectionStatus = 'Server error: ${response.statusCode}';
        });
        print('❌ Server responded with status: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isConnected = false;
        _connectionStatus = 'Connection failed: ${e.toString()}';
      });
      print('❌ Connection failed: $e');
      
      // Try alternative connection methods
      _tryAlternativeConnection();
    }
  }

  void _tryAlternativeConnection() async {
    // Try different IP addresses
    final alternativeIPs = ['192.168.1.100', '192.168.0.100', '10.0.0.100'];
    
    for (String ip in alternativeIPs) {
      try {
        final testUrl = 'http://$ip:3000/status';
        final response = await http.get(Uri.parse(testUrl)).timeout(const Duration(seconds: 3));
        
        if (response.statusCode == 200) {
          setState(() {
            _desktopUrl = 'http://$ip:3000';
            _isConnected = true;
            _connectionStatus = 'Connected to $ip';
          });
          print('✅ Connected to alternative IP: $ip');
          return;
        }
      } catch (e) {
        print('❌ Failed to connect to $ip: $e');
      }
    }
  }

  Future<void> _sendCommand(String action, Map<String, dynamic> data) async {
    if (!_isConnected) {
      print('❌ Not connected to desktop');
      return;
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_desktopUrl/command'),
        headers: {
          'Content-Type': 'application/json',
          'Connection': 'keep-alive',
        },
        body: json.encode({
          'action': action,
          'data': data,
        }),
      ).timeout(const Duration(seconds: 3));
      
      if (response.statusCode == 200) {
        print('✅ Command sent: $action');
      } else {
        print('❌ Command failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Command error: $e');
    }
  }

  void _onPanStart(DragStartDetails details) {
    if (!_isConnected) return;
    setState(() {
      _isMouseMoving = true;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isConnected) return;
    
    final delta = details.delta;
    // Use adjustable sensitivity for cursor movement
    final scaledDeltaX = delta.dx * _mouseSensitivity;
    final scaledDeltaY = delta.dy * _mouseSensitivity;
    
    print('🖱️  Sending mouse move: ${scaledDeltaX}, ${scaledDeltaY} (sensitivity: $_mouseSensitivity)');
    
    _sendCommand('mouse_move', {
      'deltaX': scaledDeltaX,
      'deltaY': scaledDeltaY,
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_isConnected) return;
    setState(() {
      _isMouseMoving = false;
    });
  }

  void _onTapDown(TapDownDetails details) {
    if (!_isConnected) return;
    
    _sendCommand('mouse_click', {
      'button': 'left',
    });
  }

  void _onLongPress() {
    if (!_isConnected) return;
    
    _sendCommand('mouse_click', {
      'button': 'right',
    });
  }

  void _onScroll(DragUpdateDetails details) {
    if (!_isConnected) return;
    
    final scrollAmount = details.delta.dy > 0 ? -3 : 3;
    _sendCommand('mouse_scroll', {
      'deltaY': scrollAmount,
    });
  }

  void _sendKey(String key) {
    if (!_isConnected) {
      print('❌ Not connected, cannot send key: $key');
      return;
    }
    
    print('🔑 Sending key: $key');
    _sendCommand('key_press', {
      'key': key,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Desktop Control'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(_isConnected ? Icons.wifi : Icons.wifi_off),
            onPressed: () {
              _checkConnection();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isConnected ? 'Connected!' : 'Connecting...'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Connection Status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: _isConnected ? Colors.green.shade100 : Colors.red.shade100,
            child: Column(
              children: [
                Text(
                  _isConnected ? '✅ Connected to Desktop' : '❌ Not Connected',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isConnected ? Colors.green.shade800 : Colors.red.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _connectionStatus,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _isConnected ? Colors.green.shade600 : Colors.red.shade600,
                    fontSize: 12,
                  ),
                ),
                if (_isConnected) ...[
                  const SizedBox(height: 8),
                  // Speed Control
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Mouse Speed: ${_mouseSensitivity.toInt()}x',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _mouseSensitivity = 2.0;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _mouseSensitivity == 2.0 ? Colors.blue : Colors.grey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                              child: const Text('Slow'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _mouseSensitivity = 4.0;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _mouseSensitivity == 4.0 ? Colors.blue : Colors.grey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                              child: const Text('Normal'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _mouseSensitivity = 6.0;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _mouseSensitivity == 6.0 ? Colors.blue : Colors.grey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                              child: const Text('Fast'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _mouseSensitivity = 8.0;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _mouseSensitivity == 8.0 ? Colors.blue : Colors.grey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                              child: const Text('Very Fast'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Test Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          _sendCommand('test', {'message': 'Test from mobile'});
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Test command sent!')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('Test'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _sendCommand('mouse_move', {'deltaX': 100, 'deltaY': 0});
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Mouse moved right!')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('Move Right'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          // Mouse Control Area
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: GestureDetector(
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                onTapDown: _onTapDown,
                onLongPress: _onLongPress,
                onVerticalDragUpdate: _onScroll,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _isMouseMoving ? Colors.blue.shade50 : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: _isMouseMoving ? Border.all(color: Colors.blue, width: 2) : null,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isMouseMoving ? Icons.touch_app : Icons.mouse, 
                            size: 50, 
                            color: _isMouseMoving ? Colors.blue : Colors.grey,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _isMouseMoving ? 'Moving Mouse...' : 'Mouse Control Area',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _isMouseMoving ? Colors.blue : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _isMouseMoving 
                              ? 'Drag to move cursor anywhere on screen'
                              : 'Touch to click, drag to move, long press for right click',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _isMouseMoving ? Colors.blue.shade600 : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ),
            ),
          ),
          
          // Keyboard Control
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.all(10),
              child: Column(
                children: [
                  const Text(
                    'Quick Keys',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 4,
                      childAspectRatio: 2,
                      crossAxisSpacing: 5,
                      mainAxisSpacing: 5,
                      children: [
                        _buildKeyButton('Ctrl', 'ctrl'),
                        _buildKeyButton('Alt', 'alt'),
                        _buildKeyButton('Shift', 'shift'),
                        _buildKeyButton('Tab', 'tab'),
                        _buildKeyButton('Enter', 'enter'),
                        _buildKeyButton('Space', 'space'),
                        _buildKeyButton('Esc', 'escape'),
                        _buildKeyButton('Del', 'delete'),
                        _buildKeyButton('↑', 'arrow_up'),
                        _buildKeyButton('↓', 'arrow_down'),
                        _buildKeyButton('←', 'arrow_left'),
                        _buildKeyButton('→', 'arrow_right'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyButton(String label, String key) {
    return ElevatedButton(
      onPressed: () => _sendKey(key),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade100,
        foregroundColor: Colors.blue.shade800,
        padding: const EdgeInsets.all(8),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
