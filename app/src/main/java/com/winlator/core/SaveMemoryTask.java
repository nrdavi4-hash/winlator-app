
package com.winlator.core;

import android.util.Log;

import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import java.util.concurrent.atomic.AtomicBoolean;

public class SaveMemoryTask extends TimerTask {

    private static final String TAG = "SaveMemoryTask";
    private static final long INTERVAL_MS = 3000;

    private Timer timer;
    private final AtomicBoolean running = new AtomicBoolean(false);

    private volatile boolean fc27Detected = false;
    private volatile int fc27PID = -1;
    private volatile long fc27MemoryUsage = 0;

    public synchronized void start() {
        if (timer != null) return;

        running.set(true);

        timer = new Timer("WinlatorMemoryMonitor", true);
        timer.scheduleAtFixedRate(this, 1000, INTERVAL_MS);

        Log.i(TAG, "Monitor de memória iniciado.");
    }

    public synchronized void stop() {
        running.set(false);

        if (timer != null) {
            timer.cancel();
            timer = null;
        }

        fc27Detected = false;
        fc27PID = -1;
        fc27MemoryUsage = 0;

        Log.i(TAG, "Monitor de memória parado.");
    }

    @Override
    public void run() {
        if (!running.get()) return;

        try {
            List<ProcessHelper.PStat> processes =
                    ProcessHelper.getChildProcesses();

            if (processes == null) return;

            boolean foundFC27 = false;

            for (ProcessHelper.PStat process : processes) {

                if (process == null || process.name == null) {
                    continue;
                }

                if (process.name.equalsIgnoreCase("FC27.exe")) {

                    foundFC27 = true;
                    fc27PID = process.pid;

                    long memory =
                            ProcessHelper.getMemoryUsage(process.pid);

                    fc27MemoryUsage = memory;
                    fc27Detected = true;

                    Log.i(TAG,
                            "FC27.exe detectado | PID: "
                            + fc27PID
                            + " | Memória: "
                            + (memory / (1024 * 1024))
                            + " MB"
                    );

                    break;
                }
            }

            if (!foundFC27 && fc27Detected) {
                fc27Detected = false;
                fc27PID = -1;
                fc27MemoryUsage = 0;

                Log.i(TAG, "FC27.exe não está mais em execução.");
            }

        } catch (Exception e) {
            Log.e(TAG, "Erro ao monitorar FC27.exe", e);
        }
    }

    public boolean isFC27Detected() {
        return fc27Detected;
    }

    public int getFC27PID() {
        return fc27PID;
    }

    public long getFC27MemoryUsage() {
        return fc27MemoryUsage;
    }

    public boolean isRunning() {
        return running.get();
    }
}
