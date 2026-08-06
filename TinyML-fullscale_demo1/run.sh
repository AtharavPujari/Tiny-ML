#!/bin/bash
set -e

# Color helpers
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=========================================================${NC}"
echo -e "${BLUE}  TinyML Vibration Predictive Maintenance Startup Script  ${NC}"
echo -e "${BLUE}=========================================================${NC}"

# 1. Verify/Setup Python Virtual Environment
if [ ! -d ".venv" ]; then
    echo -e "${YELLOW}[1/5] Creating Python virtual environment...${NC}"
    python3 -m venv .venv
fi

# Activate virtual environment
source .venv/bin/activate

# Install requirements if not already present
if ! python3 -c "import streamlit, numpy, pandas, plotly, serial" &> /dev/null; then
    echo -e "${YELLOW}[2/5] Installing Python dependencies (streamlit, numpy, pandas, plotly, pyserial)...${NC}"
    pip install --upgrade pip
    pip install streamlit numpy pandas plotly pyserial
else
    echo -e "${GREEN}[1/5] Virtual environment & dependencies ready.${NC}"
fi

# 2. Run Model Training & Codegen Pipeline
echo -e "${YELLOW}[3/5] Running host training, memory planning, and C codegen...${NC}"
python tools/train_vibration_model.py
python tools/memory_planner.py
python tools/codegen.py
echo -e "${GREEN}[3/5] CodeGen complete: main/model_config.h and main/weights.h generated.${NC}"

# 3. Compile and Run Desktop C Simulation
echo -e "${YELLOW}[4/5] Compiling and validating desktop C simulator...${NC}"
gcc -I. -Imain tools/desktop_sim.c -o tools/desktop_sim.exe -lm
./tools/desktop_sim.exe
echo -e "${GREEN}[4/5] Simulator validation successful.${NC}"

# 4. Run Streamlit Application
echo -e "${YELLOW}[5/5] Launching Streamlit Dashboard...${NC}"
echo -e "${BLUE}Streamlit dashboard will run at: http://127.0.0.1:8501${NC}"
streamlit run app.py --server.headless=true --server.address=127.0.0.1 --server.port=8501
