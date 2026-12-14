# Visual engine
Solid dark palette backgrounds with subtle nebular tint, no white gradient. Palette rows name/bg/accent/tint/10 wave colors:
Nebula #080d19 #5eead4 #6366f1 #60a5fa #c084fc #22d3ee #f472b6 #818cf8 #fbbf24 #4ade80 #fb923c #e879f9 #a5b4fc
Sacred #100d0a #fde68a #b7791f #fbbf24 #d97706 #f5d0a9 #f97316 #fef3c7 #fb7185 #a3e635 #fcd34d #c084fc #fda4af
Abyss #020d12 #99f6e4 #0891b2 #2dd4bf #38bdf8 #4ade80 #67e8f9 #818cf8 #a3e635 #22d3ee #c084fc #60a5fa #fbbf24
Prism #090911 #e879f9 #a855f7 #f472b6 #a78bfa #38bdf8 #facc15 #4ade80 #fb923c #22d3ee #818cf8 #fbbf24 #a3e635
Inferno #130809 #fbbf24 #dc2626 #f97316 #ef4444 #fbbf24 #fb7185 #fda4af #fdba74 #fef08a #e879f9 #c084fc #f5d0a9
Silver #08090d #e2e8f0 #64748b #94a3b8 #e2e8f0 #64748b #cbd5e1 #f8fafc #a5b4fc #67e8f9 #d8b4fe #fbcfe8 #a7f3d0
Prototype canvas 365px high, R=min(w*.265,h*.25,98); adapt to portrait safe area. Outer waves 260 segments, widths 2.2 or 1.65 if >7; glow 3 or 8 on cue. Unified accent on valid cue/capture. Inner formation last9 captures, rr=R*(.08+i*.68/max(1,len-1)), phase drifts ±clock*.045, amp*.8, radius rr*(1+amp*cos(n*(a-phase))+.025*cos(a-phase)); 220 segments alpha .83 width1.25. Bloom expands 9%. Orbital timer R*1.64, 48 ticks every4 major, remaining arc red last second, numeric seconds below, freeze cooldown. Nebular gradient radius max(w,h)*.7, strength .09*(1+min(streak,25)*.025), center tint, .4 half, edge transparent; black vignette 22%. Stars radiate from center, spawn dt*(5+min(streak,30)*2.7+35*(1-bloomProgress) during bloom), speed 12..37*(.5+min(streak,30)*.085)*(1+r/150), cap240, tails combo10, rainbow20. Effects high/medium/low factors 1/.6/.25. Stellar Bloom 1 or3 shockwaves, wavy ring R*(.72+.35*u), particles 18+streak or65 milestone; Chromatic Ascension milestone. Accent palette indices 0/1/2/3/4 at tiers3/5/10/15/20. Reduced motion and contrast testing required.

The home observatory background uses a soft UV-radial vignette blended toward a deep indigo tone, so the galaxy art falls naturally into the existing dark palette at the edges without a black overlay or hard border. The M I N O U mark, tagline, and decorative rule sit slightly above their prior home-screen positions as one aligned group.

The gameplay combo labels use the bundled Noto Serif in warm gold with a dark outline and offset shadow for raised relief. Grade feedback and the tap cue use the same serif face; their existing cue and grade colors remain unchanged.
