"""Internal GUI probe; run via test.sh only."""
import json, os, runpy, shlex, shutil, subprocess, sys, traceback
from pathlib import Path
root = Path(os.environ['HOME'])
assert os.environ['GSETTINGS_BACKEND'] == 'memory' and Path(os.environ['XDG_RUNTIME_DIR']) == root/'run'
assert os.environ['DBUS_SESSION_BUS_ADDRESS'] and shutil.which('sticky-panel') == str(root/'bin/sticky-panel')
entry = json.loads(Path(sys.argv.pop()).read_text())
left, right = map(shlex.split, (entry['onClick'], entry['onRightClick']))
assert left == ['sticky-panel', '--manager'] and right == ['sticky-panel', '--new']
api = runpy.run_path(shutil.which('sticky-panel'), run_name='sticky_test_subject')
app = api['Application']()
Gtk, GLib = api['Gtk'], api['GLib']
visible = lambda: [w for w in Gtk.Window.list_toplevels() if w.get_mapped() and w.__gtype__.name != 'GtkTrayIcon']
passed = False
def checks():
    yield None
    manager = app.manager.window
    assert visible() == [manager], [(w.get_name(), w.get_title(), w.get_window_type()) for w in visible()]
    before = len(app.notes)
    yield right
    assert len(app.notes) == before + 1 and sum(n.get_mapped() for n in app.notes) == 1
    for _ in range(2):
        yield left
        assert visible() == [manager] and len(app.notes) == before + 1
    print('PASS: cold manager alone; right adds one note; repeated left reuses manager and hides notes.')
steps = checks()
child = None
def tick():
    global child, passed
    try:
        if child is not None:
            if child.poll() is None: return True
            assert child.returncode == 0
        cmd = next(steps)
        child = subprocess.Popen(cmd) if cmd else None
        return True
    except StopIteration:
        passed = True
    except Exception:
        traceback.print_exc()
    app.quit()
    return False
GLib.timeout_add(250, tick)
app.run(left)
sys.exit(0 if passed else 1)
