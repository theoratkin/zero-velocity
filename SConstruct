# vim: ft=python

import os
import subprocess

gamename = 'ZeroVelocity'
lovever = '11.3'
gamever = '1.0'

gamedir = './game'
builddir = './build'
lovefile = gamename + '-' + gamever + '.love'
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
    p = subprocess.Popen(['zip', '-9', '-r', path] + files)
    p.wait()
    os.chdir(cwd)


def unzip(wd, path, outdir):
    p = subprocess.Popen(['unzip', path, '-d', outdir])
    p.wait()


def download(url, output):
    p = subprocess.Popen(['wget', url, '-O', output, '-q', '--show-progress'])
    p.wait()


def windows(arch):
    archdir = builddir + '/win' + arch
    filename = 'love-' + lovever + '-win' + arch
    zipfile = archdir + '/' + filename + '.zip'
    lovedir = archdir + '/' + filename
    loveexec = lovedir + '/love.exe'

    # Creating main directory.
    if not os.path.exists(archdir):
        os.makedirs(archdir)

    # Downloading LOVE relase from GitHub.
    if not os.path.exists(archdir):
        download(ghlink + 'love-' + lovever + '-win' + arch + '.zip', zipfile)

    # Extracting the archive.
    if not os.path.exists(lovedir):
        unzip('.', zipfile, archdir)

    # Concatenating the executable and *.love file.
    with open(lovedir + '/' + gamewinexec, 'w') as outfile:
        subprocess.run(['cat', loveexec, lovefile], stdout=outfile)

    # Zipping the whole thing.
    zip(lovedir, '../' + gamename + '-' + gamever + '-win' + arch + '.zip', ['.'])


### Main

# Creating *.love file.
zip(gamedir, '../' + lovefile, ['.'])

# Packaging for Windows
windows('64')
windows('32')
