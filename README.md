# MATLAB Interface for Yokogawa AQ6370D Optical Spectrum Analyzer

## Overview
This MATLAB application provides a graphical user interface (GUI) to establish bidirectional communication with the **Yokogawa AQ6370D Optical Spectrum Analyzer (OSA)**. It is designed to send commands to the device, acquire spectral data, and offers comprehensive recording capabilities including numerical data logging, image capturing, and video recording. 

This tool was specifically developed to monitor and analyze the transmission and reflection spectra of optical fibers in real-time during the fabrication of **Fiber Bragg Gratings (FBGs)**.

## Prerequisites
Before running the application, you must download and install the official MATLAB Instrument Driver for the Yokogawa AQ6370D. 

## Connection Configuration
The application is initially configured to communicate with the OSA via a **LAN connection**. 

**Default Connection Parameters:**
* **IP Address:** `192.168.1.35`
* **Port:** `10001`
* **Username:** `anonymous`
* **Password:** *(None)*

> **⚠️ Important:** You must modify these parameters to match your specific hardware and network setup. These settings are located at **line 410** in the source code:
> ```matlab
> ret = mexOSAComStart(4, '192.168.1.35,10001,anonymous,');
> ```

## GUI Features
The interface includes six main functional buttons:

## Screenshot
![MATLAB GUI for Yokogawa AQ6370D Optical Spectrum Analyzer](images/gui_screenshot.png)

1. **Connect to Device**: Establishes the connection with the OSA. Clicking it again will safely disconnect the device.
2. **Start Recording**: Begins recording a video of the application window. This is highly useful for capturing the dynamic evolution and changes of the spectrum over time.
3. **Other Setting**: Opens a configuration panel for adjusting device parameters. *(Note: This feature is currently a work in progress and is not yet fully implemented).*
4. **Start Saving Data**: Starts logging the spectral data over time and automatically saves the numerical data into a `.csv` file.
5. **Save as PNG**: Captures a high-quality `.png` screenshot of the application window, allowing you to save the final spectrum plot.
6. **About Us**: Displays information and credits regarding the developer.

## Author
Developed by **Dr. Shoaib Mirzaei**. 
