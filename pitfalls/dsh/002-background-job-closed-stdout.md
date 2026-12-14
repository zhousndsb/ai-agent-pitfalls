# Killed background job, then `OSError: [Errno 22]`

## Symptom

A long-running server was started as a background job. The job was killed, but the process kept
running. Some time later it died mid-work with a traceback that points at logging, not at the
real problem:

```
Traceback (most recent call last):
  File "...\tqdm\std.py", line 1298, in refresh
    self.sp(self.__str__() if msg is None else msg)
OSError: [Errno 22] Invalid argument
```

The work itself (a diffusion sampling run) failed at whatever step happened to print next.

## Root cause

The job owned the child's stdout pipe. Killing the job closed the read end. The child process
survived - it was never signalled - so every subsequent write to fd 1 hits a broken pipe.

On Windows this surfaces as `EINVAL` (`Errno 22`) rather than `EPIPE`, because the CRT reports
an invalid handle. Progress bars are the usual victim: they write constantly, so they hit it
within seconds of the job dying.

The misleading part is that the traceback lands in the logging library, so it reads like a
logging bug.

## Fix

Do not let a job own the child's stdout. Redirect to files and detach:

```powershell
Start-Process -FilePath 'D:\app\python\python.exe' `
              -ArgumentList '-s','D:\app\main.py','--listen','127.0.0.1','--port','8188' `
              -RedirectStandardOutput 'D:\app\out.log' `
              -RedirectStandardError  'D:\app\err.log' `
              -WindowStyle Hidden
```

The files persist after the launcher exits, so the child can write forever and you can still
tail the log.

If you must use a job, capture the child PID at start and kill it explicitly before killing the
job:

```powershell
$j = Start-Job { ... }
# ... later
Stop-Process -Id $childPid -Force
Stop-Job $j; Remove-Job $j
```

## Verify

Start the server, kill the launcher, then confirm the process is still alive **and** its log is
still growing:

```powershell
Get-Process python | Select-Object Id, StartTime
Get-Item D:\app\out.log | Select-Object Length, LastWriteTime
Start-Sleep 10
Get-Item D:\app\out.log | Select-Object Length, LastWriteTime   # must have changed
```

If the log grows after the launcher is gone, the child no longer depends on a pipe.

## Applies to

Windows, PowerShell 5.1 and 7.x. Any child that writes progress output - ComfyUI, ffmpeg with
`-progress`, pip, npm.
