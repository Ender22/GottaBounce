import numpy as np
from skimage.color import rgb2lab, deltaE_ciede2000
M = {
 'normal': np.eye(3),
 'deutan': np.array([[0.367322,0.860646,-0.227968],[0.280085,0.672501,0.047413],[-0.011820,0.042940,0.968881]]),
 'protan': np.array([[0.152286,1.052583,-0.204868],[0.114503,0.786281,0.099216],[-0.003882,-0.048116,1.051998]]),
 'tritan': np.array([[1.255528,-0.076749,-0.178779],[-0.078411,0.930809,0.147602],[0.004733,0.691367,0.303900]]),
}
VISIONS = ['normal','deutan','protan','tritan','grey']
def lin(c):
    c = np.asarray(c, dtype=np.float64)
    return np.where(c<=0.04045, c/12.92, ((c+0.055)/1.055)**2.4)
def delin(c):
    c = np.clip(c,0,1)
    return np.where(c<=0.0031308, c*12.92, 1.055*c**(1/2.4)-0.055)
def sim(rgb01, v):
    """rgb01: (...,3) sRGB in 0..1 -> simulated sRGB 0..1"""
    l = lin(rgb01)
    if v == 'grey':
        Y = l @ np.array([0.2126,0.7152,0.0722])
        out = np.stack([Y,Y,Y],-1)
    else:
        out = l @ M[v].T
    return delin(out)
def hex01(h):
    h = h.lstrip('#'); return np.array([int(h[i:i+2],16)/255 for i in (0,2,4)])
def de(a, b):
    return float(deltaE_ciede2000(rgb2lab(a.reshape(1,1,3)), rgb2lab(b.reshape(1,1,3)))[0,0])
