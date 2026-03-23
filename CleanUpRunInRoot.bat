@echo off
echo Cleaning up Flutter project...

:: List of folders to delete
set folders_to_delete=build .dart_tool .idea .vscode

:: Delete unnecessary folders
for %%f in (%folders_to_delete%) do (
    if exist %%f (
        echo Deleting folder: %%f
        rmdir /s /q %%f
    )
)

:: Delete pubspec.lock
if exist pubspec.lock (
    echo Deleting file: pubspec.lock
    del /q pubspec.lock
)

echo Flutter project cleaned successfully!
pause