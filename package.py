#!/usr/bin/python3

import os
import sys
import subprocess
import shutil
import glob
import tarfile

gamename = 'ZeroVelocity'
lovever = '11.3'
gamever = '1.0'

gamedir = './game'
builddir = './build'
dldir = builddir + '/.downloads'
lovefile = builddir + '/' + gamename + '-' + gamever + '.love'
desktopfile = 'desktop'
iconfile = 'media/icon.png'
appimagetool = dldir + '/appimagetool'
cwd = os.getcwd()

lovelink = 'https://github.com/love2d/love/releases/download/' + lovever + '/'
appimagelink = 'https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage'


if 'run' in sys.argv:
    p = subprocess.Popen(['love', gamedir])
    p.wait()
    exit(0)


### Function definitions

def zip(wd, path, files):
    os.chdir(wd)
    cmd = ['zip', '-9', '-r']
    if os.path.exists(path):
        cmd.append('-u')
    cmd += [path] + files
    p = subprocess.Popen(cmd)
    p.wait()
    os.chdir(cwd)


def unzip(wd, path, outdir):
    p = subprocess.Popen(['unzip', path, '-d', outdir])
    p.wait()


def download(url, output):
    p = subprocess.Popen(['wget', url, '-O', output, '-q', '--show-progress'])
    p.wait()


def cat(files, out):
    with open(out, 'wb') as outfile:
        for fname in files:
            with open(fname, 'rb') as infile:
                outfile.write(infile.read())

def make_executable(path):
    mode = os.stat(path).st_mode
    mode |= (mode & 0o444) >> 2    # copy R bits to X
    os.chmod(path, mode)


def make_appimage(src, dst):
    cmd = [appimagetool, src, dst]
    p = subprocess.Popen(cmd)
    p.wait()


def windows(arch):
    print('Building for win' + arch)

    archdir = builddir + '/win' + arch
    filename = 'love-' + lovever + '-win' + arch
    zipfile = dldir + '/' + filename + '.zip'
    lovedir = dldir + '/' + filename
    loveexec = lovedir + '/love.exe'
    gameexec = gamename + '.exe'

    # Creating build directory.
    if not os.path.exists(archdir):
        os.makedirs(archdir)

    # Downloading LOVE relase from GitHub.
    if not os.path.exists(zipfile):
        download(lovelink + filename + '.zip', zipfile)

    # Extracting the archive.
    if not os.path.exists(lovedir):
        unzip('.', zipfile, dldir)

    # Concatenating the executable and *.love file.
    cat([loveexec, lovefile], archdir + '/' + gameexec)

    # Copying DLL files and the license.
    files = glob.glob(lovedir + '/*.dll')
    files.append(lovedir + '/license.txt')
    for f in files:
        print('Copying %s to %s' % (f, archdir))
        shutil.copy2(f, archdir)


def linux(arch):
    print('Building for linux_' + arch)
    filename = 'love-' + lovever + '-linux' + '-' + arch
    appdir = dldir + '/' + filename
    apprun = appdir + '/AppRun'
    bindir = appdir + '/usr/bin'
    loveexec = bindir + '/love'
    gameexec = bindir + '/' + gamename
    targzfile = appdir + '.tar.gz'

    # Downloading LOVE relase from GitHub.
    if not os.path.exists(targzfile):
        download(lovelink + filename + '.tar.gz', targzfile)

    # Extracting the tar.gz archive
    if not os.path.exists(appdir):
        tar = tarfile.open(targzfile, "r:gz")
        tar.extractall(dldir)
        tar.close()

        # Renaming the extracted directory.
        shutil.move(dldir + '/dest', appdir)

    cat([loveexec, lovefile], gameexec)
    make_executable(gameexec)

    # Renaming love shell script to AppRun.
    shutil.copy2(appdir + '/love', apprun)

    # Replacing executable name inside AppRun.
    with open(apprun, "r+") as f:
        data = f.read().replace('/usr/bin/love', '/usr/bin/' + gamename)
        f.seek(0)
        f.write(data)
        f.truncate()

    # Copying desktop file.
    shutil.copy2(desktopfile, appdir + '/' + gamename + '.desktop')

    # Copying icon.
    shutil.copy2(iconfile, appdir + '/' + gamename + '.png')

    if not os.path.exists(appimagetool):
        download(appimagelink, appimagetool)
        make_executable(appimagetool)

    # Making appimage.
    make_appimage(appdir, builddir + '/' + gamename + '-' + gamever + '-' + arch + '.AppImage')


### Main

# Creating build directory.
if not os.path.exists(builddir):
    os.makedirs(builddir)

# Creating downloads directory.
if not os.path.exists(dldir):
    os.makedirs(dldir)

# Creating *.love file.
zip(gamedir, '../' + lovefile, ['.'])

# Packaging everything.
if 'all' in sys.argv:
    sys.argv.append('win')
    sys.argv.append('linux')

# Packaging for Windows.
if 'win' in sys.argv:
    sys.argv.append('win64')
    sys.argv.append('win32')

if 'win64'in sys.argv:
    windows('64')

if 'win32'in sys.argv:
    windows('32')

# Packaging for Linux.
if 'linux' in sys.argv:
    sys.argv.append('linux64')
    sys.argv.append('linux32')

if 'linux64' in sys.argv:
    linux('x86_64')

if 'linux32' in sys.argv:
    linux('i686')


# vim: ft=python
