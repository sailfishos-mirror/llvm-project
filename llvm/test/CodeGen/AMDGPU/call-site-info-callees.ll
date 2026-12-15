; RUN: llc -mtriple=amdgpu9.00--amdpal -global-isel=0 -stop-after=finalize-isel < %s | FileCheck --check-prefixes=CHECK,SDAG %s
; RUN: llc -mtriple=amdgpu9.00--amdpal -global-isel=1 -stop-after=finalize-isel < %s | FileCheck --check-prefixes=CHECK,GISEL %s

; The call site info of an indirect call keeps the functions in its !callees
; metadata, for calls and tail calls.

define void @callee_a() {
  ret void
}

define void @callee_b() {
  ret void
}

define amdgpu_gfx void @gfx_callee() {
  ret void
}

; CHECK-LABEL: name: call{{$}}
; CHECK: callSites:
; CHECK-NEXT: - { bb: '%bb.{{[0-9]+}}', offset: {{[0-9]+}}, fwdArgRegs: [], callees:
; CHECK-NEXT: [ '@callee_a', '@callee_b' ] }
; CHECK: SI_CALL
define void @call(ptr %fp) {
  call void %fp(), !callees !0
  ret void
}

; CHECK-LABEL: name: tail_call
; CHECK: callSites:
; CHECK-NEXT: - { bb: '%bb.{{[0-9]+}}', offset: {{[0-9]+}}, fwdArgRegs: [], callees:
; CHECK-NEXT: [ '@gfx_callee' ] }
; SDAG: SI_TCRETURN_GFX
; GISEL: SI_CALL
define amdgpu_gfx void @tail_call(ptr inreg %fp) {
  tail call amdgpu_gfx void %fp(), !callees !1
  ret void
}

; CHECK-LABEL: name: unknown_callees
; CHECK: callSites: []
define void @unknown_callees(ptr %fp) {
  call void %fp()
  ret void
}

!0 = !{ptr @callee_a, ptr @callee_b}
!1 = !{ptr @gfx_callee}
