import os
import re
import sys
import tkinter as tk
from tkinter import filedialog

def modify_makefiles(dir_path):
    wildcard_pattern = re.compile(r'=\s*\*\.\w+')
    for root, dirs, files in os.walk(dir_path):
        if os.path.basename(root) == 'src':
            for file in files:
                if file == 'Makefile':
                    with open(os.path.join(root, file), 'r+') as f:
                        content = f.read()
                        matches = wildcard_pattern.findall(content)
                        for match in matches:
                            if 'wildcard' not in match:
                                content = content.replace(match, f'= $(wildcard {match[1:].strip()})')
                        f.seek(0)
                        f.write(content)
                        f.truncate()

def browse_directory():
    dir_path = filedialog.askdirectory()
    dir_path_entry.delete(0, tk.END)
    dir_path_entry.insert(0, dir_path)

def convert():
    dir_path = dir_path_entry.get()
    modify_makefiles(dir_path)
    status_label.config(text='Conversion completed!')

if len(sys.argv) > 1:
    modify_makefiles(sys.argv[1])
else:
    root = tk.Tk()
    
    browse_button = tk.Button(root, text='Browse', command=browse_directory)
    browse_button.pack()
    
    dir_path_entry = tk.Entry(root, width=50)
    dir_path_entry.pack()
    
    convert_button = tk.Button(root, text='Convert', command=convert)
    convert_button.pack()
    
    status_label = tk.Label(root, text='')
    status_label.pack()
    
    root.mainloop()
