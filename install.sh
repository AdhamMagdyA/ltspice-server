#!/bin/bash
set -e

echo "=============================================="
echo " LTspice + Wine Installer"
echo "=============================================="

if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (sudo bash install.sh)"
  exit 1
fi

# -------- CONFIG --------
INSTALL_DIR="/opt/ltspice"
WINEPREFIX="$INSTALL_DIR/prefix"
MSI_FILE="LTspice64.msi"
TARGET_USER="${SUDO_USER:-$USER}"
LTSPICE_URL="https://ltspice.analog.com/software/LTspice64.msi"
LTSPICE_EXE="$WINEPREFIX/drive_c/Program Files/ADI/LTspice/LTspice.exe"
# ------------------------

export DEBIAN_FRONTEND=noninteractive

echo ""
echo "[1/6] Adding i386 architecture (if missing)..."
if ! dpkg --print-foreign-architectures | grep -q i386; then
    dpkg --add-architecture i386
    echo "✔ i386 architecture added"
else
    echo "✔ i386 already enabled"
fi

echo ""
echo "[2/6] Updating package lists..."
apt update -y

echo ""
echo "[3/6] Installing dependencies (if missing)..."
REQUIRED_PACKAGES=(wine64 wine32 winbind cabextract xvfb wget)

for pkg in "${REQUIRED_PACKAGES[@]}"; do
    if dpkg -s "$pkg" &>/dev/null; then
        echo "✔ $pkg already installed"
    else
        echo "Installing $pkg..."
        apt install -y "$pkg"
    fi
done

echo ""
echo "[4/6] Creating install directory..."
if [ -d "$INSTALL_DIR" ]; then
    echo "✔ $INSTALL_DIR already exists"
else
    mkdir -p "$INSTALL_DIR"
    echo "✔ Created $INSTALL_DIR"
fi

chown -R "$TARGET_USER:$TARGET_USER" "$INSTALL_DIR"

echo ""
echo "[5/6] Initializing Wine prefix..."

if [ -d "$WINEPREFIX" ]; then
    echo "✔ Wine prefix already exists"
else
    echo "Creating Wine prefix..."
    sudo -u "$TARGET_USER" bash <<EOF
export WINEPREFIX="$WINEPREFIX"
wineboot --init
sleep 3
EOF
    echo "✔ Wine prefix initialized"
fi

echo ""
echo "[6/6] Installing LTspice..."

if [ -f "$LTSPICE_EXE" ]; then
    echo "✔ LTspice already installed"
else
    TMP_DIR=$(mktemp -d)
    MSI_PATH="$TMP_DIR/LTspice64.msi"

    echo "Downloading latest LTspice installer..."
    wget -O "$MSI_PATH" "$LTSPICE_URL"

    if [ ! -f "$MSI_PATH" ]; then
        echo "ERROR: Failed to download LTspice installer"
        rm -rf "$TMP_DIR"
        exit 1
    fi

    echo "Installing LTspice..."
    sudo -u "$TARGET_USER" bash <<EOF
export WINEPREFIX="$WINEPREFIX"
wine msiexec /i "$MSI_PATH" /qn /norestart
EOF

    rm -rf "$TMP_DIR"

    if [ -f "$LTSPICE_EXE" ]; then
        echo "✔ LTspice installed successfully"
    else
        echo "ERROR: LTspice installation failed"
        exit 1
    fi
fi

echo ""
echo "[Final Step] Creating system-wide headless launcher..."

cat > /usr/local/bin/ltspice <<EOF
#!/bin/bash
export WINEPREFIX="$WINEPREFIX"
exec xvfb-run -a wine "\$WINEPREFIX/drive_c/Program Files/ADI/LTspice/LTspice.exe" -b -Run "\$@"
EOF

chmod +x /usr/local/bin/ltspice

echo "✔ Launcher ready at /usr/local/bin/ltspice"

echo ""
echo "=============================================="
echo " Installation Complete"
echo "=============================================="
echo "Run simulations using:"
echo "    ltspice your_file.asc"