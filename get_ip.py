#!/usr/bin/env python3
import socket

def get_local_ip():
    try:
        # Connect to a remote server to get local IP
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except:
        return "127.0.0.1"

if __name__ == "__main__":
    ip = get_local_ip()
    print(f"🖥️  Your Mac's IP Address: {ip}")
    print(f"🌐 Desktop Control URL: http://{ip}:3000")
    print(f"📱 Use this IP in your mobile app: {ip}")
