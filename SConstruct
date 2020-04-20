# vim: ft=python

import os
import subprocess
import shutil
import glob

gamename = 'ZeroVelocity'
lovever = '11.3'
gamever = '1.0'

gamedir = './game'
builddir = './build'
dldir = builddir + '/.downloads'
lovefile = builddir + '/' + gamename + '-' + gamever + '.love'
gamewinexec = gamename + '.exe'
cwd = os.getcwd()

ghlink = 'https://github.com/love2d/love/releases/download/' + lovever + '/'


if 'run' in COMMAND_LINE_TARGETS:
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


def windows(arch):
    print('Building for win' + arch)

    archdir = builddir + '/win' + arch
    filename = 'love-' + lovever + '-win' + arch
    zipfile = dldir + '/' + filename + '.zip'
    lovedir = dldir + '/' + filename
    loveexec = lovedir + '/love.exe'

    # Creating downloads directory.
    if not os.path.exists(dldir):
        os.makedirs(dldir)

    # Creating build directory.
    if not os.path.exists(archdir):
        os.makedirs(archdir)

    # Downloading LOVE relase from GitHub.
    if not os.path.exists(zipfile):
        download(ghlink + 'love-' + lovever + '-win' + arch + '.zip', zipfile)

    # Extracting the archive.
    if not os.path.exists(lovedir):
        unzip('.', zipfile, dldir)

    # Concatenating the executable and *.love file.
    with open(archdir + '/' + gamewinexec, 'w') as outfile:
        subprocess.run(['cat', loveexec, lovefile], stdout=outfile)

    # Copying DLL files and the license.
    files = glob.glob(lovedir + '/*.dll')
    files.append(lovedir + '/license.txt')
    for f in files:
        print('Copying %s to %s' % (f, archdir))
        shutil.copy2(f, archdir)


### Main

# Creating build directory.
if not os.path.exists(builddir):
    os.makedirs(builddir)

# Creating *.love file.
zip(gamedir, '../' + lovefile, ['.'])

# Packaging for Windows
windows('64')
windows('32')
