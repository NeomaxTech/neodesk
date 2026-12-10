//! Neo Desk: the signal frame on a Windows client. While a technician controls
//! this computer, a 4 px amber band runs around every monitor. It ignores the
//! mouse, never takes focus and is kept out of screen capture, so the
//! technician's picture shows the screen without it.

use std::{
    sync::{
        atomic::{AtomicBool, Ordering},
        Mutex,
    },
    time::{Duration, Instant},
};
use winapi::{
    shared::{
        minwindef::{BOOL, LPARAM, LRESULT, TRUE, UINT, WPARAM},
        windef::{HDC, HMONITOR, HWND, LPRECT, RECT},
    },
    um::{
        libloaderapi::GetModuleHandleW,
        shellscalingapi::{GetDpiForMonitor, MDT_EFFECTIVE_DPI},
        wingdi::{CreateSolidBrush, RGB},
        winuser::*,
    },
};

static ON: AtomicBool = AtomicBool::new(false);
static STARTED: Mutex<bool> = Mutex::new(false);

/// Signal colour from the design (#f2a93b).
const SIGNAL: (u8, u8, u8) = (0xf2, 0xa9, 0x3b);
/// Windows 10 2004+: leave the window out of screen capture.
const WDA_EXCLUDEFROMCAPTURE: u32 = 0x11;

/// Shows the frame while `on` is true, hides it otherwise.
pub fn set(on: bool) {
    ON.store(on, Ordering::SeqCst);
    if !on {
        return;
    }
    let mut started = STARTED.lock().unwrap();
    if !*started {
        *started = true;
        std::thread::spawn(run);
    }
}

fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(std::iter::once(0)).collect()
}

unsafe extern "system" fn wnd_proc(hwnd: HWND, msg: UINT, w: WPARAM, l: LPARAM) -> LRESULT {
    if msg == WM_NCHITTEST {
        return HTTRANSPARENT as LRESULT;
    }
    DefWindowProcW(hwnd, msg, w, l)
}

unsafe extern "system" fn add_monitor(m: HMONITOR, _: HDC, r: LPRECT, data: LPARAM) -> BOOL {
    let list = &mut *(data as *mut Vec<(RECT, i32)>);
    let mut dpi_x = 96u32;
    let mut dpi_y = 96u32;
    if GetDpiForMonitor(m, MDT_EFFECTIVE_DPI, &mut dpi_x, &mut dpi_y) != 0 {
        dpi_x = 96;
    }
    let width = ((4 * dpi_x + 48) / 96).max(2) as i32;
    list.push((*r, width));
    TRUE
}

fn monitors() -> Vec<(RECT, i32)> {
    let mut list: Vec<(RECT, i32)> = Vec::new();
    unsafe {
        EnumDisplayMonitors(
            std::ptr::null_mut(),
            std::ptr::null(),
            Some(add_monitor),
            &mut list as *mut _ as LPARAM,
        );
    }
    list
}

fn same(a: &[(RECT, i32)], b: &[(RECT, i32)]) -> bool {
    a.len() == b.len()
        && a.iter().zip(b).all(|((x, xw), (y, yw))| {
            xw == yw
                && x.left == y.left
                && x.top == y.top
                && x.right == y.right
                && x.bottom == y.bottom
        })
}

struct Bands {
    class: Vec<u16>,
    hwnds: Vec<HWND>,
    layout: Vec<(RECT, i32)>,
}

impl Bands {
    unsafe fn show(&mut self) {
        let layout = monitors();
        if !self.hwnds.is_empty() && same(&layout, &self.layout) {
            for &h in &self.hwnds {
                SetWindowPos(
                    h,
                    HWND_TOPMOST,
                    0,
                    0,
                    0,
                    0,
                    SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_SHOWWINDOW,
                );
            }
            return;
        }
        self.hide();
        let module = GetModuleHandleW(std::ptr::null());
        for (r, w) in &layout {
            let (x, y) = (r.left, r.top);
            let (cx, cy) = (r.right - r.left, r.bottom - r.top);
            for (bx, by, bw, bh) in [
                (x, y, cx, *w),
                (x, y + cy - w, cx, *w),
                (x, y, *w, cy),
                (x + cx - w, y, *w, cy),
            ] {
                let h = CreateWindowExW(
                    WS_EX_TOPMOST
                        | WS_EX_TOOLWINDOW
                        | WS_EX_NOACTIVATE
                        | WS_EX_TRANSPARENT
                        | WS_EX_LAYERED,
                    self.class.as_ptr(),
                    std::ptr::null(),
                    WS_POPUP,
                    bx,
                    by,
                    bw,
                    bh,
                    std::ptr::null_mut(),
                    std::ptr::null_mut(),
                    module,
                    std::ptr::null_mut(),
                );
                if h.is_null() {
                    continue;
                }
                SetLayeredWindowAttributes(h, 0, 255, LWA_ALPHA);
                SetWindowDisplayAffinity(h, WDA_EXCLUDEFROMCAPTURE);
                ShowWindow(h, SW_SHOWNOACTIVATE);
                self.hwnds.push(h);
            }
        }
        self.layout = layout;
    }

    unsafe fn hide(&mut self) {
        for h in self.hwnds.drain(..) {
            DestroyWindow(h);
        }
        self.layout.clear();
    }
}

fn run() {
    unsafe {
        let class = wide("NeoDeskSignalFrame");
        let (r, g, b) = SIGNAL;
        let wc = WNDCLASSEXW {
            cbSize: std::mem::size_of::<WNDCLASSEXW>() as u32,
            style: 0,
            lpfnWndProc: Some(wnd_proc),
            cbClsExtra: 0,
            cbWndExtra: 0,
            hInstance: GetModuleHandleW(std::ptr::null()),
            hIcon: std::ptr::null_mut(),
            hCursor: std::ptr::null_mut(),
            hbrBackground: CreateSolidBrush(RGB(r, g, b)),
            lpszMenuName: std::ptr::null(),
            lpszClassName: class.as_ptr(),
            hIconSm: std::ptr::null_mut(),
        };
        if RegisterClassExW(&wc) == 0 {
            hbb_common::log::error!("nd frame: RegisterClassExW failed");
        }
        let mut bands = Bands {
            class,
            hwnds: Vec::new(),
            layout: Vec::new(),
        };
        let mut refreshed = Instant::now() - Duration::from_secs(10);
        loop {
            let on = ON.load(Ordering::SeqCst);
            if on && (bands.hwnds.is_empty() || refreshed.elapsed() >= Duration::from_secs(2)) {
                bands.show();
                refreshed = Instant::now();
            } else if !on && !bands.hwnds.is_empty() {
                bands.hide();
            }
            let mut msg: MSG = std::mem::zeroed();
            while PeekMessageW(&mut msg, std::ptr::null_mut(), 0, 0, PM_REMOVE) != 0 {
                TranslateMessage(&msg);
                DispatchMessageW(&msg);
            }
            std::thread::sleep(Duration::from_millis(100));
        }
    }
}
