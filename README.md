# Date-Fortune

A daily fortune generator that creates personalized fortunes for each day of the year using a local LLM (Ollama), and displays them in your terminal or system login messages.

## Overview

This project consists of two main scripts:
- **`generator.sh`**: Generates fortunes for all 366 days of a year using a local LLM API
- **`fortune.sh`**: Displays the fortune for the current date

## Prerequisites

Before using this project, ensure you have the following installed:

1. **Ollama** - Local LLM server
   - Install from: https://ollama.ai
   - Start the Ollama service: `ollama serve`
   - Pull the required model: `ollama pull gpt-oss:20b`
   - Verify the API is accessible at `http://localhost:11434/api/generate`

2. **jq** - JSON processor
   - On Debian/Ubuntu: `sudo apt-get install jq`
   - On Arch: `sudo pacman -S jq`
   - On Fedora: `sudo dnf install jq`
   - On macOS: `brew install jq`

3. **curl** - HTTP client (usually pre-installed)
   - Verify: `curl --version`

4. **bash** - Shell interpreter (version 4.0+)
   - Verify: `bash --version`

5. **date** - GNU date command (for date manipulation)
   - Usually pre-installed on Linux systems

## Step-by-Step Instructions

### Step 1: Clone or Navigate to the Project Directory

```bash
cd /home/will/Date-Fortune
```

### Step 2: Make Scripts Executable

```bash
chmod +x generator.sh fortune.sh
```

### Step 3: Verify Ollama is Running

Ensure Ollama is running and the API is accessible:

```bash
# Check if Ollama service is running
curl http://localhost:11434/api/tags

# If not running, start it:
ollama serve
```

### Step 4: Generate Fortunes

Run the generator script to create fortunes for all 366 days:

```bash
./generator.sh
```

**What this does:**
- Creates a `fortunes/` directory if it doesn't exist
- Generates one fortune file per day in format `MM-DD.txt` (e.g., `01-15.txt` for January 15th)
- Shows progress with timing information and ETA
- Uses the configured LLM model to generate context-aware fortunes

**Expected output:**
```
📅 01-01 | Gen: 15s | Done:   1/366 | Elapsed: 00h:00m:15s | ETA: 01h:30m:45s
📅 01-02 | Gen: 14s | Done:   2/366 | Elapsed: 00h:00m:29s | ETA: 01h:28m:30s
...
✅ All 366 fortunes generated in ./fortunes
⏱ Total time: 01h:32m:15s
```

**Note:** This process can take 1-2 hours depending on your hardware and model speed. The script will continue even if interrupted, but will regenerate existing files.

### Step 5: Test the Fortune Display

Test that `fortune.sh` works correctly:

```bash
./fortune.sh
```

**Expected output:**
```
Greetings from, hostname on 2024-01-15,
[Your fortune text for today]
```

### Step 6: Integrate into System

Choose one or more of the following integration methods:

#### Option A: Terminal Startup (Shell Profile)

Add to your shell profile to display fortunes on every new terminal:

**For Bash:**
```bash
echo '/home/will/Date-Fortune/fortune.sh' >> ~/.bashrc
```

**For Zsh:**
```bash
echo '/home/will/Date-Fortune/fortune.sh' >> ~/.zshrc
```

**For Fish:**
```bash
echo '/home/will/Date-Fortune/fortune.sh' >> ~/.config/fish/config.fish
```

**Reload your shell:**
```bash
source ~/.bashrc  # or ~/.zshrc, etc.
```

#### Option B: System Login Message (`/etc/issue`)

Display fortunes on TTY login screens:

1. Edit `/etc/issue`:
   ```bash
   sudo nano /etc/issue
   ```

2. Add the following line:
   ```
   $(/move/to/location/shared/Date-Fortune/fortune.sh)
   ```

3. For SSH logins, also edit `/etc/issue.net`:
   ```bash
   sudo nano /etc/issue.net
   ```
   Add the same line.

**Note:** The `$(...)` syntax may not work in `/etc/issue`. For a static approach, create a script that updates `/etc/issue` periodically (see Option D).

#### Option C: Message of the Day (MOTD)

Display fortunes in MOTD (shown after SSH login):

1. Create a MOTD script:
   ```bash
   sudo nano /etc/motd.d/date-fortune
   ```

2. Add the following content:
   ```bash
   #!/bin/bash
   /some-location/Date-Fortune/fortune.sh
   ```

3. Make it executable:
   ```bash
   sudo chmod +x /etc/motd.d/date-fortune
   ```

4. Some systems use `/etc/motd` directly. Check your system's MOTD configuration:
   ```bash
   # For systems using update-motd
   sudo update-motd
   ```

#### Option D: Automated Daily Update (Systemd Timer)

Create a systemd service to update `/etc/issue` daily:

1. Create service file:
   ```bash
   sudo nano /etc/systemd/system/date-fortune-issue.service
   ```

2. Add content:
   ```ini
   [Unit]
   Description=Update /etc/issue with daily fortune
   
   [Service]
   Type=oneshot
   ExecStart=/bin/bash -c '/some-location/Date-Fortune/fortune.sh > /tmp/fortune.txt && cat /tmp/fortune.txt > /etc/issue'
   ```

3. Create timer file:
   ```bash
   sudo nano /etc/systemd/system/date-fortune-issue.timer
   ```

4. Add content:
   ```ini
   [Unit]
   Description=Daily fortune update timer
   Requires=date-fortune-issue.service
   
   [Timer]
   OnCalendar=daily
   OnBootSec=5min
   
   [Install]
   WantedBy=timers.target
   ```

5. Enable and start:
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable date-fortune-issue.timer
   sudo systemctl start date-fortune-issue.timer
   ```

## Customization and Modification

### Changing the LLM Model

Edit `generator.sh` and modify the `MODEL` variable:

```bash
MODEL="llama2"  # or any other model you have in Ollama
```

Available models can be listed with:
```bash
ollama list
```

### Changing the API URL

If Ollama is running on a different host or port, modify `API_URL` in `generator.sh`:

```bash
API_URL="http://192.168.1.100:11434/api/generate"
```

### Modifying the Fortune Prompt

Edit the `generate_fortune` function in `generator.sh` to change:
- The interests list (lines 40-72)
- The prompt structure (lines 31-75)
- The tone or style of fortunes

### Changing the Output Directory

Modify the `OUTDIR` variable in `generator.sh`:

```bash
OUTDIR="my-fortunes"  # Change from "fortunes" to "my-fortunes"
```

### Customizing the Fortune Display

Edit `fortune.sh` to modify:
- The greeting message (line 16)
- The format of the output
- Additional system information

Example modification:
```bash
# Add more system info
echo "Greetings from $hostname ($os) on $(date +'%Y-%m-%d %H:%M:%S'),"
echo ""
echo "$fortune"
echo ""
```

### Generating Fortunes for a Different Year

Modify the date range in `generator.sh` (lines 88-89):

```bash
current="2025-01-01"
end="2025-12-31"
```

**Note:** You'll also need to update the date calculation in `generate_fortune` function (line 25) to match the year.

### Using Absolute Paths

If you move the scripts or want to use them from anywhere, update `fortune.sh` to use absolute paths:

```bash
FORTUNE_DIR="/home/will/Date-Fortune"
fortune_file="${FORTUNE_DIR}/fortunes/${month}-${day}.txt"
```

## Troubleshooting

### Ollama API Not Responding

- Check if Ollama is running: `ps aux | grep ollama`
- Verify the API endpoint: `curl http://localhost:11434/api/tags`
- Check firewall settings if using remote Ollama instance

### jq Command Not Found

- Install jq using your package manager (see Prerequisites)
- Verify installation: `which jq`

### Date Command Errors

- Ensure you're using GNU date (not BSD date on macOS)
- On macOS, install GNU date: `brew install coreutils`
- Use `gdate` instead of `date` if using macOS with coreutils

### Fortune File Not Found

- Ensure `generator.sh` has been run successfully
- Check that the `fortunes/` directory exists and contains files
- Verify the date format matches: `MM-DD.txt` (e.g., `01-15.txt`)

### Permission Denied

- Make scripts executable: `chmod +x generator.sh fortune.sh`
- For system integration, ensure proper permissions on `/etc/issue` or `/etc/motd`

## File Structure

```
Date-Fortune/
├── generator.sh      # Script to generate all fortunes
├── fortune.sh        # Script to display today's fortune
├── fortunes/         # Directory containing generated fortunes (MM-DD.txt format)
└── README.md         # This file
```

## License

This project is provided as-is for personal use.

