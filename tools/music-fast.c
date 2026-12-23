    /* Local 44.1 kHz stereo fast path. Keep the kernel phase and rounding. */
    if (!devc->noconversion && devc->samplesize==4 && devc->format==AFMT_S16_LE &&
        devc->cnvsrcrate==3528 && devc->cnvdstrate==3840) {
        unsigned int head=devc->cnvbufhead;
        int count=devc->cnvbufcount;
        int phase=devc->cnvd;
        int pos=devc->intbufcount;
        while (pos<INTBUFSIZE && count>=8) {
            short *p=(short *)&devc->cnvbuf[head];
            short *q=(short *)&devc->cnvbuf[(head+4)&2047];
            short *out=(short *)&devc->intbuf[pos];
            out[0]=(p[0]*phase + q[0]*(3840-phase))/3840;
            out[1]=(p[1]*phase + q[1]*(3840-phase))/3840;
            pos+=4;
            phase-=3528;
            if (phase<0) { phase+=3840; count-=4; head=(head+4)&2047; }
        }
        devc->cnvbufhead=head; devc->cnvbufcount=count;
        devc->cnvd=phase; devc->intbufcount=pos;
        preempt_enable();
        return;
    }
