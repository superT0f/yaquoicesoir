/**  compile with :
 * $ gcc -shared -fPIC -o libx11fix.so x11_fix.c -lX11
 * use to force XInitThreads and fix linux run.
 * @see Makefile:flutter-run
 **/
#include <X11/Xlib.h>

void __attribute__((constructor)) init_x11_threads()
{
    XInitThreads();
}