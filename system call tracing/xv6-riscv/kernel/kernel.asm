
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	37813103          	ld	sp,888(sp) # 8000a378 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	03e000ef          	jal	80000054 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80000022:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    80000026:	577d                	li	a4,-1
    80000028:	177e                	slli	a4,a4,0x3f
    8000002a:	8fd9                	or	a5,a5,a4

static inline void
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000002c:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80000030:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000034:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    80000038:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r"(x));
    8000003c:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    80000040:	000f4737          	lui	a4,0xf4
    80000044:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000048:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    8000004a:	14d79073          	csrw	stimecmp,a5
}
    8000004e:	6422                	ld	s0,8(sp)
    80000050:	0141                	addi	sp,sp,16
    80000052:	8082                	ret

0000000080000054 <start>:
{
    80000054:	1141                	addi	sp,sp,-16
    80000056:	e406                	sd	ra,8(sp)
    80000058:	e022                	sd	s0,0(sp)
    8000005a:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    8000005c:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000060:	7779                	lui	a4,0xffffe
    80000062:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdb137>
    80000066:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000068:	6705                	lui	a4,0x1
    8000006a:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000006e:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    80000070:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    80000074:	00001797          	auipc	a5,0x1
    80000078:	dba78793          	addi	a5,a5,-582 # 80000e2e <main>
    8000007c:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    80000080:	4781                	li	a5,0
    80000082:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    80000086:	67c1                	lui	a5,0x10
    80000088:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000008a:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    8000008e:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    80000092:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    80000096:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    8000009a:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    8000009e:	57fd                	li	a5,-1
    800000a0:	83a9                	srli	a5,a5,0xa
    800000a2:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    800000a6:	47bd                	li	a5,15
    800000a8:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    800000ac:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    800000b0:	4705                	li	a4,1
    800000b2:	1776                	slli	a4,a4,0x3d
    800000b4:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    800000b6:	30a79073          	csrw	0x30a,a5
  timerinit();
    800000ba:	f63ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    800000be:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c2:	2781                	sext.w	a5,a5
}

static inline void
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r"(x));
    800000c4:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c6:	30200073          	mret
}
    800000ca:	60a2                	ld	ra,8(sp)
    800000cc:	6402                	ld	s0,0(sp)
    800000ce:	0141                	addi	sp,sp,16
    800000d0:	8082                	ret

00000000800000d2 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d2:	7119                	addi	sp,sp,-128
    800000d4:	fc86                	sd	ra,120(sp)
    800000d6:	f8a2                	sd	s0,112(sp)
    800000d8:	f4a6                	sd	s1,104(sp)
    800000da:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    800000dc:	06c05a63          	blez	a2,80000150 <consolewrite+0x7e>
    800000e0:	f0ca                	sd	s2,96(sp)
    800000e2:	ecce                	sd	s3,88(sp)
    800000e4:	e8d2                	sd	s4,80(sp)
    800000e6:	e4d6                	sd	s5,72(sp)
    800000e8:	e0da                	sd	s6,64(sp)
    800000ea:	fc5e                	sd	s7,56(sp)
    800000ec:	f862                	sd	s8,48(sp)
    800000ee:	f466                	sd	s9,40(sp)
    800000f0:	8aaa                	mv	s5,a0
    800000f2:	8b2e                	mv	s6,a1
    800000f4:	8a32                	mv	s4,a2
  int i = 0;
    800000f6:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    800000f8:	02000c13          	li	s8,32
    800000fc:	02000c93          	li	s9,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000100:	5bfd                	li	s7,-1
    80000102:	a035                	j	8000012e <consolewrite+0x5c>
    if (nn > n - i)
    80000104:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80000108:	86ce                	mv	a3,s3
    8000010a:	01648633          	add	a2,s1,s6
    8000010e:	85d6                	mv	a1,s5
    80000110:	f8040513          	addi	a0,s0,-128
    80000114:	1be020ef          	jal	800022d2 <either_copyin>
    80000118:	03750e63          	beq	a0,s7,80000154 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    8000011c:	85ce                	mv	a1,s3
    8000011e:	f8040513          	addi	a0,s0,-128
    80000122:	786000ef          	jal	800008a8 <uartwrite>
    i += nn;
    80000126:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    8000012a:	0144da63          	bge	s1,s4,8000013e <consolewrite+0x6c>
    if (nn > n - i)
    8000012e:	409a093b          	subw	s2,s4,s1
    80000132:	0009079b          	sext.w	a5,s2
    80000136:	fcfc57e3          	bge	s8,a5,80000104 <consolewrite+0x32>
    8000013a:	8966                	mv	s2,s9
    8000013c:	b7e1                	j	80000104 <consolewrite+0x32>
    8000013e:	7906                	ld	s2,96(sp)
    80000140:	69e6                	ld	s3,88(sp)
    80000142:	6a46                	ld	s4,80(sp)
    80000144:	6aa6                	ld	s5,72(sp)
    80000146:	6b06                	ld	s6,64(sp)
    80000148:	7be2                	ld	s7,56(sp)
    8000014a:	7c42                	ld	s8,48(sp)
    8000014c:	7ca2                	ld	s9,40(sp)
    8000014e:	a819                	j	80000164 <consolewrite+0x92>
  int i = 0;
    80000150:	4481                	li	s1,0
    80000152:	a809                	j	80000164 <consolewrite+0x92>
    80000154:	7906                	ld	s2,96(sp)
    80000156:	69e6                	ld	s3,88(sp)
    80000158:	6a46                	ld	s4,80(sp)
    8000015a:	6aa6                	ld	s5,72(sp)
    8000015c:	6b06                	ld	s6,64(sp)
    8000015e:	7be2                	ld	s7,56(sp)
    80000160:	7c42                	ld	s8,48(sp)
    80000162:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    80000164:	8526                	mv	a0,s1
    80000166:	70e6                	ld	ra,120(sp)
    80000168:	7446                	ld	s0,112(sp)
    8000016a:	74a6                	ld	s1,104(sp)
    8000016c:	6109                	addi	sp,sp,128
    8000016e:	8082                	ret

0000000080000170 <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000170:	711d                	addi	sp,sp,-96
    80000172:	ec86                	sd	ra,88(sp)
    80000174:	e8a2                	sd	s0,80(sp)
    80000176:	e4a6                	sd	s1,72(sp)
    80000178:	e0ca                	sd	s2,64(sp)
    8000017a:	fc4e                	sd	s3,56(sp)
    8000017c:	f852                	sd	s4,48(sp)
    8000017e:	f456                	sd	s5,40(sp)
    80000180:	f05a                	sd	s6,32(sp)
    80000182:	1080                	addi	s0,sp,96
    80000184:	8aaa                	mv	s5,a0
    80000186:	8a2e                	mv	s4,a1
    80000188:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    8000018a:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018e:	00012517          	auipc	a0,0x12
    80000192:	23250513          	addi	a0,a0,562 # 800123c0 <cons>
    80000196:	23b000ef          	jal	80000bd0 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    8000019a:	00012497          	auipc	s1,0x12
    8000019e:	22648493          	addi	s1,s1,550 # 800123c0 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    800001a2:	00012917          	auipc	s2,0x12
    800001a6:	2b690913          	addi	s2,s2,694 # 80012458 <cons+0x98>
  while (n > 0) {
    800001aa:	0d305463          	blez	s3,80000272 <consoleread+0x102>
    while (cons.r == cons.w) {
    800001ae:	0984a783          	lw	a5,152(s1)
    800001b2:	09c4a703          	lw	a4,156(s1)
    800001b6:	0af71963          	bne	a4,a5,80000268 <consoleread+0xf8>
      if (killed(myproc())) {
    800001ba:	728010ef          	jal	800018e2 <myproc>
    800001be:	78f010ef          	jal	8000214c <killed>
    800001c2:	e925                	bnez	a0,80000232 <consoleread+0xc2>
      sleep_prepare(&cons.r);
    800001c4:	854a                	mv	a0,s2
    800001c6:	52d010ef          	jal	80001ef2 <sleep_prepare>
      release(&cons.lock);
    800001ca:	8526                	mv	a0,s1
    800001cc:	291000ef          	jal	80000c5c <release>
      sleep();
    800001d0:	55f010ef          	jal	80001f2e <sleep>
      acquire(&cons.lock);
    800001d4:	8526                	mv	a0,s1
    800001d6:	1fb000ef          	jal	80000bd0 <acquire>
    while (cons.r == cons.w) {
    800001da:	0984a783          	lw	a5,152(s1)
    800001de:	09c4a703          	lw	a4,156(s1)
    800001e2:	fcf70ce3          	beq	a4,a5,800001ba <consoleread+0x4a>
    800001e6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001e8:	00012717          	auipc	a4,0x12
    800001ec:	1d870713          	addi	a4,a4,472 # 800123c0 <cons>
    800001f0:	0017869b          	addiw	a3,a5,1
    800001f4:	08d72c23          	sw	a3,152(a4)
    800001f8:	07f7f693          	andi	a3,a5,127
    800001fc:	9736                	add	a4,a4,a3
    800001fe:	01874703          	lbu	a4,24(a4)
    80000202:	00070b9b          	sext.w	s7,a4

    if (c == C('D')) { // end-of-file
    80000206:	4691                	li	a3,4
    80000208:	04db8663          	beq	s7,a3,80000254 <consoleread+0xe4>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    8000020c:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000210:	4685                	li	a3,1
    80000212:	faf40613          	addi	a2,s0,-81
    80000216:	85d2                	mv	a1,s4
    80000218:	8556                	mv	a0,s5
    8000021a:	06c020ef          	jal	80002286 <either_copyout>
    8000021e:	57fd                	li	a5,-1
    80000220:	04f50863          	beq	a0,a5,80000270 <consoleread+0x100>
      break;

    dst++;
    80000224:	0a05                	addi	s4,s4,1
    --n;
    80000226:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    80000228:	47a9                	li	a5,10
    8000022a:	04fb8d63          	beq	s7,a5,80000284 <consoleread+0x114>
    8000022e:	6be2                	ld	s7,24(sp)
    80000230:	bfad                	j	800001aa <consoleread+0x3a>
        release(&cons.lock);
    80000232:	00012517          	auipc	a0,0x12
    80000236:	18e50513          	addi	a0,a0,398 # 800123c0 <cons>
    8000023a:	223000ef          	jal	80000c5c <release>
        return -1;
    8000023e:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000240:	60e6                	ld	ra,88(sp)
    80000242:	6446                	ld	s0,80(sp)
    80000244:	64a6                	ld	s1,72(sp)
    80000246:	6906                	ld	s2,64(sp)
    80000248:	79e2                	ld	s3,56(sp)
    8000024a:	7a42                	ld	s4,48(sp)
    8000024c:	7aa2                	ld	s5,40(sp)
    8000024e:	7b02                	ld	s6,32(sp)
    80000250:	6125                	addi	sp,sp,96
    80000252:	8082                	ret
      if (n < target) {
    80000254:	0009871b          	sext.w	a4,s3
    80000258:	01677a63          	bgeu	a4,s6,8000026c <consoleread+0xfc>
        cons.r--;
    8000025c:	00012717          	auipc	a4,0x12
    80000260:	1ef72e23          	sw	a5,508(a4) # 80012458 <cons+0x98>
    80000264:	6be2                	ld	s7,24(sp)
    80000266:	a031                	j	80000272 <consoleread+0x102>
    80000268:	ec5e                	sd	s7,24(sp)
    8000026a:	bfbd                	j	800001e8 <consoleread+0x78>
    8000026c:	6be2                	ld	s7,24(sp)
    8000026e:	a011                	j	80000272 <consoleread+0x102>
    80000270:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000272:	00012517          	auipc	a0,0x12
    80000276:	14e50513          	addi	a0,a0,334 # 800123c0 <cons>
    8000027a:	1e3000ef          	jal	80000c5c <release>
  return target - n;
    8000027e:	413b053b          	subw	a0,s6,s3
    80000282:	bf7d                	j	80000240 <consoleread+0xd0>
    80000284:	6be2                	ld	s7,24(sp)
    80000286:	b7f5                	j	80000272 <consoleread+0x102>

0000000080000288 <consputc>:
{
    80000288:	1141                	addi	sp,sp,-16
    8000028a:	e406                	sd	ra,8(sp)
    8000028c:	e022                	sd	s0,0(sp)
    8000028e:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    80000290:	10000793          	li	a5,256
    80000294:	00f50863          	beq	a0,a5,800002a4 <consputc+0x1c>
    uartputc_sync(c);
    80000298:	6b6000ef          	jal	8000094e <uartputc_sync>
}
    8000029c:	60a2                	ld	ra,8(sp)
    8000029e:	6402                	ld	s0,0(sp)
    800002a0:	0141                	addi	sp,sp,16
    800002a2:	8082                	ret
    uartputc_sync('\b');
    800002a4:	4521                	li	a0,8
    800002a6:	6a8000ef          	jal	8000094e <uartputc_sync>
    uartputc_sync(' ');
    800002aa:	02000513          	li	a0,32
    800002ae:	6a0000ef          	jal	8000094e <uartputc_sync>
    uartputc_sync('\b');
    800002b2:	4521                	li	a0,8
    800002b4:	69a000ef          	jal	8000094e <uartputc_sync>
    800002b8:	b7d5                	j	8000029c <consputc+0x14>

00000000800002ba <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002ba:	1101                	addi	sp,sp,-32
    800002bc:	ec06                	sd	ra,24(sp)
    800002be:	e822                	sd	s0,16(sp)
    800002c0:	e426                	sd	s1,8(sp)
    800002c2:	1000                	addi	s0,sp,32
    800002c4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002c6:	00012517          	auipc	a0,0x12
    800002ca:	0fa50513          	addi	a0,a0,250 # 800123c0 <cons>
    800002ce:	103000ef          	jal	80000bd0 <acquire>

  switch (c) {
    800002d2:	47d5                	li	a5,21
    800002d4:	08f48f63          	beq	s1,a5,80000372 <consoleintr+0xb8>
    800002d8:	0297c563          	blt	a5,s1,80000302 <consoleintr+0x48>
    800002dc:	47a1                	li	a5,8
    800002de:	0ef48463          	beq	s1,a5,800003c6 <consoleintr+0x10c>
    800002e2:	47c1                	li	a5,16
    800002e4:	10f49563          	bne	s1,a5,800003ee <consoleintr+0x134>
  case C('P'): // Print process list.
    procdump();
    800002e8:	036020ef          	jal	8000231e <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    800002ec:	00012517          	auipc	a0,0x12
    800002f0:	0d450513          	addi	a0,a0,212 # 800123c0 <cons>
    800002f4:	169000ef          	jal	80000c5c <release>
}
    800002f8:	60e2                	ld	ra,24(sp)
    800002fa:	6442                	ld	s0,16(sp)
    800002fc:	64a2                	ld	s1,8(sp)
    800002fe:	6105                	addi	sp,sp,32
    80000300:	8082                	ret
  switch (c) {
    80000302:	07f00793          	li	a5,127
    80000306:	0cf48063          	beq	s1,a5,800003c6 <consoleintr+0x10c>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    8000030a:	00012717          	auipc	a4,0x12
    8000030e:	0b670713          	addi	a4,a4,182 # 800123c0 <cons>
    80000312:	0a072783          	lw	a5,160(a4)
    80000316:	09872703          	lw	a4,152(a4)
    8000031a:	9f99                	subw	a5,a5,a4
    8000031c:	07f00713          	li	a4,127
    80000320:	fcf766e3          	bltu	a4,a5,800002ec <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000324:	47b5                	li	a5,13
    80000326:	0cf48763          	beq	s1,a5,800003f4 <consoleintr+0x13a>
      consputc(c);
    8000032a:	8526                	mv	a0,s1
    8000032c:	f5dff0ef          	jal	80000288 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000330:	00012797          	auipc	a5,0x12
    80000334:	09078793          	addi	a5,a5,144 # 800123c0 <cons>
    80000338:	0a07a683          	lw	a3,160(a5)
    8000033c:	0016871b          	addiw	a4,a3,1
    80000340:	0007061b          	sext.w	a2,a4
    80000344:	0ae7a023          	sw	a4,160(a5)
    80000348:	07f6f693          	andi	a3,a3,127
    8000034c:	97b6                	add	a5,a5,a3
    8000034e:	00978c23          	sb	s1,24(a5)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    80000352:	47a9                	li	a5,10
    80000354:	0cf48563          	beq	s1,a5,8000041e <consoleintr+0x164>
    80000358:	4791                	li	a5,4
    8000035a:	0cf48263          	beq	s1,a5,8000041e <consoleintr+0x164>
    8000035e:	00012797          	auipc	a5,0x12
    80000362:	0fa7a783          	lw	a5,250(a5) # 80012458 <cons+0x98>
    80000366:	9f1d                	subw	a4,a4,a5
    80000368:	08000793          	li	a5,128
    8000036c:	f8f710e3          	bne	a4,a5,800002ec <consoleintr+0x32>
    80000370:	a07d                	j	8000041e <consoleintr+0x164>
    80000372:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    80000374:	00012717          	auipc	a4,0x12
    80000378:	04c70713          	addi	a4,a4,76 # 800123c0 <cons>
    8000037c:	0a072783          	lw	a5,160(a4)
    80000380:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000384:	00012497          	auipc	s1,0x12
    80000388:	03c48493          	addi	s1,s1,60 # 800123c0 <cons>
    while (cons.e != cons.w &&
    8000038c:	4929                	li	s2,10
    8000038e:	02f70863          	beq	a4,a5,800003be <consoleintr+0x104>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    80000392:	37fd                	addiw	a5,a5,-1
    80000394:	07f7f713          	andi	a4,a5,127
    80000398:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    8000039a:	01874703          	lbu	a4,24(a4)
    8000039e:	03270263          	beq	a4,s2,800003c2 <consoleintr+0x108>
      cons.e--;
    800003a2:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003a6:	10000513          	li	a0,256
    800003aa:	edfff0ef          	jal	80000288 <consputc>
    while (cons.e != cons.w &&
    800003ae:	0a04a783          	lw	a5,160(s1)
    800003b2:	09c4a703          	lw	a4,156(s1)
    800003b6:	fcf71ee3          	bne	a4,a5,80000392 <consoleintr+0xd8>
    800003ba:	6902                	ld	s2,0(sp)
    800003bc:	bf05                	j	800002ec <consoleintr+0x32>
    800003be:	6902                	ld	s2,0(sp)
    800003c0:	b735                	j	800002ec <consoleintr+0x32>
    800003c2:	6902                	ld	s2,0(sp)
    800003c4:	b725                	j	800002ec <consoleintr+0x32>
    if (cons.e != cons.w) {
    800003c6:	00012717          	auipc	a4,0x12
    800003ca:	ffa70713          	addi	a4,a4,-6 # 800123c0 <cons>
    800003ce:	0a072783          	lw	a5,160(a4)
    800003d2:	09c72703          	lw	a4,156(a4)
    800003d6:	f0f70be3          	beq	a4,a5,800002ec <consoleintr+0x32>
      cons.e--;
    800003da:	37fd                	addiw	a5,a5,-1
    800003dc:	00012717          	auipc	a4,0x12
    800003e0:	08f72223          	sw	a5,132(a4) # 80012460 <cons+0xa0>
      consputc(BACKSPACE);
    800003e4:	10000513          	li	a0,256
    800003e8:	ea1ff0ef          	jal	80000288 <consputc>
    800003ec:	b701                	j	800002ec <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    800003ee:	ee048fe3          	beqz	s1,800002ec <consoleintr+0x32>
    800003f2:	bf21                	j	8000030a <consoleintr+0x50>
      consputc(c);
    800003f4:	4529                	li	a0,10
    800003f6:	e93ff0ef          	jal	80000288 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003fa:	00012797          	auipc	a5,0x12
    800003fe:	fc678793          	addi	a5,a5,-58 # 800123c0 <cons>
    80000402:	0a07a703          	lw	a4,160(a5)
    80000406:	0017069b          	addiw	a3,a4,1
    8000040a:	0006861b          	sext.w	a2,a3
    8000040e:	0ad7a023          	sw	a3,160(a5)
    80000412:	07f77713          	andi	a4,a4,127
    80000416:	97ba                	add	a5,a5,a4
    80000418:	4729                	li	a4,10
    8000041a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000041e:	00012797          	auipc	a5,0x12
    80000422:	02c7af23          	sw	a2,62(a5) # 8001245c <cons+0x9c>
        wakeup(&cons.r);
    80000426:	00012517          	auipc	a0,0x12
    8000042a:	03250513          	addi	a0,a0,50 # 80012458 <cons+0x98>
    8000042e:	331010ef          	jal	80001f5e <wakeup>
    80000432:	bd6d                	j	800002ec <consoleintr+0x32>

0000000080000434 <consoleinit>:

void
consoleinit(void)
{
    80000434:	1141                	addi	sp,sp,-16
    80000436:	e406                	sd	ra,8(sp)
    80000438:	e022                	sd	s0,0(sp)
    8000043a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000043c:	00007597          	auipc	a1,0x7
    80000440:	bc458593          	addi	a1,a1,-1084 # 80007000 <etext>
    80000444:	00012517          	auipc	a0,0x12
    80000448:	f7c50513          	addi	a0,a0,-132 # 800123c0 <cons>
    8000044c:	70e000ef          	jal	80000b5a <initlock>

  uartinit();
    80000450:	400000ef          	jal	80000850 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000454:	00022797          	auipc	a5,0x22
    80000458:	0dc78793          	addi	a5,a5,220 # 80022530 <devsw>
    8000045c:	00000717          	auipc	a4,0x0
    80000460:	d1470713          	addi	a4,a4,-748 # 80000170 <consoleread>
    80000464:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000466:	00000717          	auipc	a4,0x0
    8000046a:	c6c70713          	addi	a4,a4,-916 # 800000d2 <consolewrite>
    8000046e:	ef98                	sd	a4,24(a5)
}
    80000470:	60a2                	ld	ra,8(sp)
    80000472:	6402                	ld	s0,0(sp)
    80000474:	0141                	addi	sp,sp,16
    80000476:	8082                	ret

0000000080000478 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000478:	7139                	addi	sp,sp,-64
    8000047a:	fc06                	sd	ra,56(sp)
    8000047c:	f822                	sd	s0,48(sp)
    8000047e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    80000480:	c219                	beqz	a2,80000486 <printint+0xe>
    80000482:	08054063          	bltz	a0,80000502 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    80000486:	4881                	li	a7,0
    80000488:	fc840693          	addi	a3,s0,-56

  i = 0;
    8000048c:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    8000048e:	00007617          	auipc	a2,0x7
    80000492:	35a60613          	addi	a2,a2,858 # 800077e8 <digits>
    80000496:	883e                	mv	a6,a5
    80000498:	2785                	addiw	a5,a5,1
    8000049a:	02b57733          	remu	a4,a0,a1
    8000049e:	9732                	add	a4,a4,a2
    800004a0:	00074703          	lbu	a4,0(a4)
    800004a4:	00e68023          	sb	a4,0(a3)
  } while ((x /= base) != 0);
    800004a8:	872a                	mv	a4,a0
    800004aa:	02b55533          	divu	a0,a0,a1
    800004ae:	0685                	addi	a3,a3,1
    800004b0:	feb773e3          	bgeu	a4,a1,80000496 <printint+0x1e>

  if (sign)
    800004b4:	00088a63          	beqz	a7,800004c8 <printint+0x50>
    buf[i++] = '-';
    800004b8:	1781                	addi	a5,a5,-32
    800004ba:	97a2                	add	a5,a5,s0
    800004bc:	02d00713          	li	a4,45
    800004c0:	fee78423          	sb	a4,-24(a5)
    800004c4:	0028079b          	addiw	a5,a6,2

  while (--i >= 0)
    800004c8:	02f05963          	blez	a5,800004fa <printint+0x82>
    800004cc:	f426                	sd	s1,40(sp)
    800004ce:	f04a                	sd	s2,32(sp)
    800004d0:	fc840713          	addi	a4,s0,-56
    800004d4:	00f704b3          	add	s1,a4,a5
    800004d8:	fff70913          	addi	s2,a4,-1
    800004dc:	993e                	add	s2,s2,a5
    800004de:	37fd                	addiw	a5,a5,-1
    800004e0:	1782                	slli	a5,a5,0x20
    800004e2:	9381                	srli	a5,a5,0x20
    800004e4:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004e8:	fff4c503          	lbu	a0,-1(s1)
    800004ec:	d9dff0ef          	jal	80000288 <consputc>
  while (--i >= 0)
    800004f0:	14fd                	addi	s1,s1,-1
    800004f2:	ff249be3          	bne	s1,s2,800004e8 <printint+0x70>
    800004f6:	74a2                	ld	s1,40(sp)
    800004f8:	7902                	ld	s2,32(sp)
}
    800004fa:	70e2                	ld	ra,56(sp)
    800004fc:	7442                	ld	s0,48(sp)
    800004fe:	6121                	addi	sp,sp,64
    80000500:	8082                	ret
    x = -xx;
    80000502:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    80000506:	4885                	li	a7,1
    x = -xx;
    80000508:	b741                	j	80000488 <printint+0x10>

000000008000050a <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000050a:	7131                	addi	sp,sp,-192
    8000050c:	fc86                	sd	ra,120(sp)
    8000050e:	f8a2                	sd	s0,112(sp)
    80000510:	e8d2                	sd	s4,80(sp)
    80000512:	0100                	addi	s0,sp,128
    80000514:	8a2a                	mv	s4,a0
    80000516:	e40c                	sd	a1,8(s0)
    80000518:	e810                	sd	a2,16(s0)
    8000051a:	ec14                	sd	a3,24(s0)
    8000051c:	f018                	sd	a4,32(s0)
    8000051e:	f41c                	sd	a5,40(s0)
    80000520:	03043823          	sd	a6,48(s0)
    80000524:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    80000528:	0000a797          	auipc	a5,0xa
    8000052c:	e6c7a783          	lw	a5,-404(a5) # 8000a394 <panicking>
    80000530:	c3a1                	beqz	a5,80000570 <printk+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000532:	00840793          	addi	a5,s0,8
    80000536:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000053a:	000a4503          	lbu	a0,0(s4)
    8000053e:	28050763          	beqz	a0,800007cc <printk+0x2c2>
    80000542:	f4a6                	sd	s1,104(sp)
    80000544:	f0ca                	sd	s2,96(sp)
    80000546:	ecce                	sd	s3,88(sp)
    80000548:	e4d6                	sd	s5,72(sp)
    8000054a:	e0da                	sd	s6,64(sp)
    8000054c:	f862                	sd	s8,48(sp)
    8000054e:	f466                	sd	s9,40(sp)
    80000550:	f06a                	sd	s10,32(sp)
    80000552:	ec6e                	sd	s11,24(sp)
    80000554:	4981                	li	s3,0
    if (cx != '%') {
    80000556:	02500a93          	li	s5,37
    c1 = c2 = 0;
    if (c0)
      c1 = fmt[i + 1] & 0xff;
    if (c1)
      c2 = fmt[i + 2] & 0xff;
    if (c0 == 'd') {
    8000055a:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if (c0 == 'l' && c1 == 'd') {
    8000055e:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    80000562:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    80000566:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    8000056a:	07000d93          	li	s11,112
    8000056e:	a01d                	j	80000594 <printk+0x8a>
    acquire(&pr.lock);
    80000570:	00012517          	auipc	a0,0x12
    80000574:	ef850513          	addi	a0,a0,-264 # 80012468 <pr>
    80000578:	658000ef          	jal	80000bd0 <acquire>
    8000057c:	bf5d                	j	80000532 <printk+0x28>
      consputc(cx);
    8000057e:	d0bff0ef          	jal	80000288 <consputc>
      continue;
    80000582:	84ce                	mv	s1,s3
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    80000584:	0014899b          	addiw	s3,s1,1
    80000588:	013a07b3          	add	a5,s4,s3
    8000058c:	0007c503          	lbu	a0,0(a5)
    80000590:	20050b63          	beqz	a0,800007a6 <printk+0x29c>
    if (cx != '%') {
    80000594:	ff5515e3          	bne	a0,s5,8000057e <printk+0x74>
    i++;
    80000598:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i + 0] & 0xff;
    8000059c:	009a07b3          	add	a5,s4,s1
    800005a0:	0007c903          	lbu	s2,0(a5)
    if (c0)
    800005a4:	20090b63          	beqz	s2,800007ba <printk+0x2b0>
      c1 = fmt[i + 1] & 0xff;
    800005a8:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    800005ac:	86be                	mv	a3,a5
    if (c1)
    800005ae:	c789                	beqz	a5,800005b8 <printk+0xae>
      c2 = fmt[i + 2] & 0xff;
    800005b0:	009a0733          	add	a4,s4,s1
    800005b4:	00274683          	lbu	a3,2(a4)
    if (c0 == 'd') {
    800005b8:	03690963          	beq	s2,s6,800005ea <printk+0xe0>
    } else if (c0 == 'l' && c1 == 'd') {
    800005bc:	05890363          	beq	s2,s8,80000602 <printk+0xf8>
    } else if (c0 == 'u') {
    800005c0:	0d990663          	beq	s2,s9,8000068c <printk+0x182>
    } else if (c0 == 'x') {
    800005c4:	11a90d63          	beq	s2,s10,800006de <printk+0x1d4>
    } else if (c0 == 'p') {
    800005c8:	15b90663          	beq	s2,s11,80000714 <printk+0x20a>
      printptr(va_arg(ap, uint64));
    } else if (c0 == 'c') {
    800005cc:	06300793          	li	a5,99
    800005d0:	18f90563          	beq	s2,a5,8000075a <printk+0x250>
      consputc(va_arg(ap, uint));
    } else if (c0 == 's') {
    800005d4:	07300793          	li	a5,115
    800005d8:	18f90b63          	beq	s2,a5,8000076e <printk+0x264>
      if ((s = va_arg(ap, char *)) == 0)
        s = "(null)";
      for (; *s; s++)
        consputc(*s);
    } else if (c0 == '%') {
    800005dc:	03591b63          	bne	s2,s5,80000612 <printk+0x108>
      consputc('%');
    800005e0:	02500513          	li	a0,37
    800005e4:	ca5ff0ef          	jal	80000288 <consputc>
    800005e8:	bf71                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, int), 10, 1);
    800005ea:	f8843783          	ld	a5,-120(s0)
    800005ee:	00878713          	addi	a4,a5,8
    800005f2:	f8e43423          	sd	a4,-120(s0)
    800005f6:	4605                	li	a2,1
    800005f8:	45a9                	li	a1,10
    800005fa:	4388                	lw	a0,0(a5)
    800005fc:	e7dff0ef          	jal	80000478 <printint>
    80000600:	b751                	j	80000584 <printk+0x7a>
    } else if (c0 == 'l' && c1 == 'd') {
    80000602:	01678f63          	beq	a5,s6,80000620 <printk+0x116>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    80000606:	03878b63          	beq	a5,s8,8000063c <printk+0x132>
    } else if (c0 == 'l' && c1 == 'u') {
    8000060a:	09978e63          	beq	a5,s9,800006a6 <printk+0x19c>
    } else if (c0 == 'l' && c1 == 'x') {
    8000060e:	0fa78563          	beq	a5,s10,800006f8 <printk+0x1ee>
    } else if (c0 == 0) {
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80000612:	8556                	mv	a0,s5
    80000614:	c75ff0ef          	jal	80000288 <consputc>
      consputc(c0);
    80000618:	854a                	mv	a0,s2
    8000061a:	c6fff0ef          	jal	80000288 <consputc>
    8000061e:	b79d                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000620:	f8843783          	ld	a5,-120(s0)
    80000624:	00878713          	addi	a4,a5,8
    80000628:	f8e43423          	sd	a4,-120(s0)
    8000062c:	4605                	li	a2,1
    8000062e:	45a9                	li	a1,10
    80000630:	6388                	ld	a0,0(a5)
    80000632:	e47ff0ef          	jal	80000478 <printint>
      i += 1;
    80000636:	0029849b          	addiw	s1,s3,2
    8000063a:	b7a9                	j	80000584 <printk+0x7a>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    8000063c:	06400793          	li	a5,100
    80000640:	02f68863          	beq	a3,a5,80000670 <printk+0x166>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    80000644:	07500793          	li	a5,117
    80000648:	06f68d63          	beq	a3,a5,800006c2 <printk+0x1b8>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    8000064c:	07800793          	li	a5,120
    80000650:	fcf691e3          	bne	a3,a5,80000612 <printk+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    80000654:	f8843783          	ld	a5,-120(s0)
    80000658:	00878713          	addi	a4,a5,8
    8000065c:	f8e43423          	sd	a4,-120(s0)
    80000660:	4601                	li	a2,0
    80000662:	45c1                	li	a1,16
    80000664:	6388                	ld	a0,0(a5)
    80000666:	e13ff0ef          	jal	80000478 <printint>
      i += 2;
    8000066a:	0039849b          	addiw	s1,s3,3
    8000066e:	bf19                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000670:	f8843783          	ld	a5,-120(s0)
    80000674:	00878713          	addi	a4,a5,8
    80000678:	f8e43423          	sd	a4,-120(s0)
    8000067c:	4605                	li	a2,1
    8000067e:	45a9                	li	a1,10
    80000680:	6388                	ld	a0,0(a5)
    80000682:	df7ff0ef          	jal	80000478 <printint>
      i += 2;
    80000686:	0039849b          	addiw	s1,s3,3
    8000068a:	bded                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    8000068c:	f8843783          	ld	a5,-120(s0)
    80000690:	00878713          	addi	a4,a5,8
    80000694:	f8e43423          	sd	a4,-120(s0)
    80000698:	4601                	li	a2,0
    8000069a:	45a9                	li	a1,10
    8000069c:	0007e503          	lwu	a0,0(a5)
    800006a0:	dd9ff0ef          	jal	80000478 <printint>
    800006a4:	b5c5                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006a6:	f8843783          	ld	a5,-120(s0)
    800006aa:	00878713          	addi	a4,a5,8
    800006ae:	f8e43423          	sd	a4,-120(s0)
    800006b2:	4601                	li	a2,0
    800006b4:	45a9                	li	a1,10
    800006b6:	6388                	ld	a0,0(a5)
    800006b8:	dc1ff0ef          	jal	80000478 <printint>
      i += 1;
    800006bc:	0029849b          	addiw	s1,s3,2
    800006c0:	b5d1                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006c2:	f8843783          	ld	a5,-120(s0)
    800006c6:	00878713          	addi	a4,a5,8
    800006ca:	f8e43423          	sd	a4,-120(s0)
    800006ce:	4601                	li	a2,0
    800006d0:	45a9                	li	a1,10
    800006d2:	6388                	ld	a0,0(a5)
    800006d4:	da5ff0ef          	jal	80000478 <printint>
      i += 2;
    800006d8:	0039849b          	addiw	s1,s3,3
    800006dc:	b565                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    800006de:	f8843783          	ld	a5,-120(s0)
    800006e2:	00878713          	addi	a4,a5,8
    800006e6:	f8e43423          	sd	a4,-120(s0)
    800006ea:	4601                	li	a2,0
    800006ec:	45c1                	li	a1,16
    800006ee:	0007e503          	lwu	a0,0(a5)
    800006f2:	d87ff0ef          	jal	80000478 <printint>
    800006f6:	b579                	j	80000584 <printk+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    800006f8:	f8843783          	ld	a5,-120(s0)
    800006fc:	00878713          	addi	a4,a5,8
    80000700:	f8e43423          	sd	a4,-120(s0)
    80000704:	4601                	li	a2,0
    80000706:	45c1                	li	a1,16
    80000708:	6388                	ld	a0,0(a5)
    8000070a:	d6fff0ef          	jal	80000478 <printint>
      i += 1;
    8000070e:	0029849b          	addiw	s1,s3,2
    80000712:	bd8d                	j	80000584 <printk+0x7a>
    80000714:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80000716:	f8843783          	ld	a5,-120(s0)
    8000071a:	00878713          	addi	a4,a5,8
    8000071e:	f8e43423          	sd	a4,-120(s0)
    80000722:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80000726:	03000513          	li	a0,48
    8000072a:	b5fff0ef          	jal	80000288 <consputc>
  consputc('x');
    8000072e:	07800513          	li	a0,120
    80000732:	b57ff0ef          	jal	80000288 <consputc>
    80000736:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000738:	00007b97          	auipc	s7,0x7
    8000073c:	0b0b8b93          	addi	s7,s7,176 # 800077e8 <digits>
    80000740:	03c9d793          	srli	a5,s3,0x3c
    80000744:	97de                	add	a5,a5,s7
    80000746:	0007c503          	lbu	a0,0(a5)
    8000074a:	b3fff0ef          	jal	80000288 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000074e:	0992                	slli	s3,s3,0x4
    80000750:	397d                	addiw	s2,s2,-1
    80000752:	fe0917e3          	bnez	s2,80000740 <printk+0x236>
    80000756:	7be2                	ld	s7,56(sp)
    80000758:	b535                	j	80000584 <printk+0x7a>
      consputc(va_arg(ap, uint));
    8000075a:	f8843783          	ld	a5,-120(s0)
    8000075e:	00878713          	addi	a4,a5,8
    80000762:	f8e43423          	sd	a4,-120(s0)
    80000766:	4388                	lw	a0,0(a5)
    80000768:	b21ff0ef          	jal	80000288 <consputc>
    8000076c:	bd21                	j	80000584 <printk+0x7a>
      if ((s = va_arg(ap, char *)) == 0)
    8000076e:	f8843783          	ld	a5,-120(s0)
    80000772:	00878713          	addi	a4,a5,8
    80000776:	f8e43423          	sd	a4,-120(s0)
    8000077a:	0007b903          	ld	s2,0(a5)
    8000077e:	00090d63          	beqz	s2,80000798 <printk+0x28e>
      for (; *s; s++)
    80000782:	00094503          	lbu	a0,0(s2)
    80000786:	de050fe3          	beqz	a0,80000584 <printk+0x7a>
        consputc(*s);
    8000078a:	affff0ef          	jal	80000288 <consputc>
      for (; *s; s++)
    8000078e:	0905                	addi	s2,s2,1
    80000790:	00094503          	lbu	a0,0(s2)
    80000794:	f97d                	bnez	a0,8000078a <printk+0x280>
    80000796:	b3fd                	j	80000584 <printk+0x7a>
        s = "(null)";
    80000798:	00007917          	auipc	s2,0x7
    8000079c:	87090913          	addi	s2,s2,-1936 # 80007008 <etext+0x8>
      for (; *s; s++)
    800007a0:	02800513          	li	a0,40
    800007a4:	b7dd                	j	8000078a <printk+0x280>
    800007a6:	74a6                	ld	s1,104(sp)
    800007a8:	7906                	ld	s2,96(sp)
    800007aa:	69e6                	ld	s3,88(sp)
    800007ac:	6aa6                	ld	s5,72(sp)
    800007ae:	6b06                	ld	s6,64(sp)
    800007b0:	7c42                	ld	s8,48(sp)
    800007b2:	7ca2                	ld	s9,40(sp)
    800007b4:	7d02                	ld	s10,32(sp)
    800007b6:	6de2                	ld	s11,24(sp)
    800007b8:	a811                	j	800007cc <printk+0x2c2>
    800007ba:	74a6                	ld	s1,104(sp)
    800007bc:	7906                	ld	s2,96(sp)
    800007be:	69e6                	ld	s3,88(sp)
    800007c0:	6aa6                	ld	s5,72(sp)
    800007c2:	6b06                	ld	s6,64(sp)
    800007c4:	7c42                	ld	s8,48(sp)
    800007c6:	7ca2                	ld	s9,40(sp)
    800007c8:	7d02                	ld	s10,32(sp)
    800007ca:	6de2                	ld	s11,24(sp)
    }
  }
  va_end(ap);

  if (panicking == 0)
    800007cc:	0000a797          	auipc	a5,0xa
    800007d0:	bc87a783          	lw	a5,-1080(a5) # 8000a394 <panicking>
    800007d4:	c799                	beqz	a5,800007e2 <printk+0x2d8>
    release(&pr.lock);

  return 0;
}
    800007d6:	4501                	li	a0,0
    800007d8:	70e6                	ld	ra,120(sp)
    800007da:	7446                	ld	s0,112(sp)
    800007dc:	6a46                	ld	s4,80(sp)
    800007de:	6129                	addi	sp,sp,192
    800007e0:	8082                	ret
    release(&pr.lock);
    800007e2:	00012517          	auipc	a0,0x12
    800007e6:	c8650513          	addi	a0,a0,-890 # 80012468 <pr>
    800007ea:	472000ef          	jal	80000c5c <release>
  return 0;
    800007ee:	b7e5                	j	800007d6 <printk+0x2cc>

00000000800007f0 <panic>:

void
panic(char *s)
{
    800007f0:	1101                	addi	sp,sp,-32
    800007f2:	ec06                	sd	ra,24(sp)
    800007f4:	e822                	sd	s0,16(sp)
    800007f6:	e426                	sd	s1,8(sp)
    800007f8:	e04a                	sd	s2,0(sp)
    800007fa:	1000                	addi	s0,sp,32
    800007fc:	84aa                	mv	s1,a0
  panicking = 1;
    800007fe:	4905                	li	s2,1
    80000800:	0000a797          	auipc	a5,0xa
    80000804:	b927aa23          	sw	s2,-1132(a5) # 8000a394 <panicking>
  printk("panic: ");
    80000808:	00007517          	auipc	a0,0x7
    8000080c:	81050513          	addi	a0,a0,-2032 # 80007018 <etext+0x18>
    80000810:	cfbff0ef          	jal	8000050a <printk>
  printk("%s\n", s);
    80000814:	85a6                	mv	a1,s1
    80000816:	00007517          	auipc	a0,0x7
    8000081a:	80a50513          	addi	a0,a0,-2038 # 80007020 <etext+0x20>
    8000081e:	cedff0ef          	jal	8000050a <printk>
  panicked = 1; // freeze uart output from other CPUs
    80000822:	0000a797          	auipc	a5,0xa
    80000826:	b727a723          	sw	s2,-1170(a5) # 8000a390 <panicked>
  for (;;)
    8000082a:	a001                	j	8000082a <panic+0x3a>

000000008000082c <printkinit>:
    ;
}

void
printkinit(void)
{
    8000082c:	1141                	addi	sp,sp,-16
    8000082e:	e406                	sd	ra,8(sp)
    80000830:	e022                	sd	s0,0(sp)
    80000832:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000834:	00006597          	auipc	a1,0x6
    80000838:	7f458593          	addi	a1,a1,2036 # 80007028 <etext+0x28>
    8000083c:	00012517          	auipc	a0,0x12
    80000840:	c2c50513          	addi	a0,a0,-980 # 80012468 <pr>
    80000844:	316000ef          	jal	80000b5a <initlock>
}
    80000848:	60a2                	ld	ra,8(sp)
    8000084a:	6402                	ld	s0,0(sp)
    8000084c:	0141                	addi	sp,sp,16
    8000084e:	8082                	ret

0000000080000850 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    80000850:	1141                	addi	sp,sp,-16
    80000852:	e406                	sd	ra,8(sp)
    80000854:	e022                	sd	s0,0(sp)
    80000856:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000858:	100007b7          	lui	a5,0x10000
    8000085c:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000860:	10000737          	lui	a4,0x10000
    80000864:	f8000693          	li	a3,-128
    80000868:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    8000086c:	468d                	li	a3,3
    8000086e:	10000637          	lui	a2,0x10000
    80000872:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000876:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000087a:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000087e:	10000737          	lui	a4,0x10000
    80000882:	461d                	li	a2,7
    80000884:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000888:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    8000088c:	00006597          	auipc	a1,0x6
    80000890:	7a458593          	addi	a1,a1,1956 # 80007030 <etext+0x30>
    80000894:	00012517          	auipc	a0,0x12
    80000898:	bec50513          	addi	a0,a0,-1044 # 80012480 <tx_lock>
    8000089c:	2be000ef          	jal	80000b5a <initlock>
}
    800008a0:	60a2                	ld	ra,8(sp)
    800008a2:	6402                	ld	s0,0(sp)
    800008a4:	0141                	addi	sp,sp,16
    800008a6:	8082                	ret

00000000800008a8 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008a8:	715d                	addi	sp,sp,-80
    800008aa:	e486                	sd	ra,72(sp)
    800008ac:	e0a2                	sd	s0,64(sp)
    800008ae:	fc26                	sd	s1,56(sp)
    800008b0:	ec56                	sd	s5,24(sp)
    800008b2:	0880                	addi	s0,sp,80
    800008b4:	8aaa                	mv	s5,a0
    800008b6:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008b8:	00012517          	auipc	a0,0x12
    800008bc:	bc850513          	addi	a0,a0,-1080 # 80012480 <tx_lock>
    800008c0:	310000ef          	jal	80000bd0 <acquire>

  int i = 0;
  while (i < n) {
    800008c4:	06905963          	blez	s1,80000936 <uartwrite+0x8e>
    800008c8:	f84a                	sd	s2,48(sp)
    800008ca:	f44e                	sd	s3,40(sp)
    800008cc:	f052                	sd	s4,32(sp)
    800008ce:	e85a                	sd	s6,16(sp)
    800008d0:	e45e                	sd	s7,8(sp)
    800008d2:	8a56                	mv	s4,s5
    800008d4:	9aa6                	add	s5,s5,s1
    while (tx_busy != 0) {
    800008d6:	0000a917          	auipc	s2,0xa
    800008da:	ac690913          	addi	s2,s2,-1338 # 8000a39c <tx_busy>
      // wait for a UART interrupt to set tx_busy to 0.
      sleep_prepare(&tx_chan);
    800008de:	0000a997          	auipc	s3,0xa
    800008e2:	aba98993          	addi	s3,s3,-1350 # 8000a398 <tx_chan>
      release(&tx_lock);
    800008e6:	00012497          	auipc	s1,0x12
    800008ea:	b9a48493          	addi	s1,s1,-1126 # 80012480 <tx_lock>
      sleep();
      acquire(&tx_lock);
    }
    WriteReg(THR, buf[i]);
    800008ee:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    800008f2:	4b05                	li	s6,1
    800008f4:	a805                	j	80000924 <uartwrite+0x7c>
      sleep_prepare(&tx_chan);
    800008f6:	854e                	mv	a0,s3
    800008f8:	5fa010ef          	jal	80001ef2 <sleep_prepare>
      release(&tx_lock);
    800008fc:	8526                	mv	a0,s1
    800008fe:	35e000ef          	jal	80000c5c <release>
      sleep();
    80000902:	62c010ef          	jal	80001f2e <sleep>
      acquire(&tx_lock);
    80000906:	8526                	mv	a0,s1
    80000908:	2c8000ef          	jal	80000bd0 <acquire>
    while (tx_busy != 0) {
    8000090c:	00092783          	lw	a5,0(s2)
    80000910:	f3fd                	bnez	a5,800008f6 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000912:	000a4783          	lbu	a5,0(s4)
    80000916:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000091a:	01692023          	sw	s6,0(s2)
  while (i < n) {
    8000091e:	0a05                	addi	s4,s4,1
    80000920:	015a0663          	beq	s4,s5,8000092c <uartwrite+0x84>
    while (tx_busy != 0) {
    80000924:	00092783          	lw	a5,0(s2)
    80000928:	f7f9                	bnez	a5,800008f6 <uartwrite+0x4e>
    8000092a:	b7e5                	j	80000912 <uartwrite+0x6a>
    8000092c:	7942                	ld	s2,48(sp)
    8000092e:	79a2                	ld	s3,40(sp)
    80000930:	7a02                	ld	s4,32(sp)
    80000932:	6b42                	ld	s6,16(sp)
    80000934:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000936:	00012517          	auipc	a0,0x12
    8000093a:	b4a50513          	addi	a0,a0,-1206 # 80012480 <tx_lock>
    8000093e:	31e000ef          	jal	80000c5c <release>
}
    80000942:	60a6                	ld	ra,72(sp)
    80000944:	6406                	ld	s0,64(sp)
    80000946:	74e2                	ld	s1,56(sp)
    80000948:	6ae2                	ld	s5,24(sp)
    8000094a:	6161                	addi	sp,sp,80
    8000094c:	8082                	ret

000000008000094e <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000094e:	1101                	addi	sp,sp,-32
    80000950:	ec06                	sd	ra,24(sp)
    80000952:	e822                	sd	s0,16(sp)
    80000954:	e426                	sd	s1,8(sp)
    80000956:	1000                	addi	s0,sp,32
    80000958:	84aa                	mv	s1,a0
  if (panicking == 0)
    8000095a:	0000a797          	auipc	a5,0xa
    8000095e:	a3a7a783          	lw	a5,-1478(a5) # 8000a394 <panicking>
    80000962:	cf95                	beqz	a5,8000099e <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    80000964:	0000a797          	auipc	a5,0xa
    80000968:	a2c7a783          	lw	a5,-1492(a5) # 8000a390 <panicked>
    8000096c:	ef85                	bnez	a5,800009a4 <uartputc_sync+0x56>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000096e:	10000737          	lui	a4,0x10000
    80000972:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000974:	00074783          	lbu	a5,0(a4)
    80000978:	0207f793          	andi	a5,a5,32
    8000097c:	dfe5                	beqz	a5,80000974 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000097e:	0ff4f513          	zext.b	a0,s1
    80000982:	100007b7          	lui	a5,0x10000
    80000986:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    8000098a:	0000a797          	auipc	a5,0xa
    8000098e:	a0a7a783          	lw	a5,-1526(a5) # 8000a394 <panicking>
    80000992:	cb91                	beqz	a5,800009a6 <uartputc_sync+0x58>
    pop_off();
}
    80000994:	60e2                	ld	ra,24(sp)
    80000996:	6442                	ld	s0,16(sp)
    80000998:	64a2                	ld	s1,8(sp)
    8000099a:	6105                	addi	sp,sp,32
    8000099c:	8082                	ret
    push_off();
    8000099e:	1fc000ef          	jal	80000b9a <push_off>
    800009a2:	b7c9                	j	80000964 <uartputc_sync+0x16>
    for (;;)
    800009a4:	a001                	j	800009a4 <uartputc_sync+0x56>
    pop_off();
    800009a6:	26a000ef          	jal	80000c10 <pop_off>
}
    800009aa:	b7ed                	j	80000994 <uartputc_sync+0x46>

00000000800009ac <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009ac:	1101                	addi	sp,sp,-32
    800009ae:	ec06                	sd	ra,24(sp)
    800009b0:	e822                	sd	s0,16(sp)
    800009b2:	e426                	sd	s1,8(sp)
    800009b4:	e04a                	sd	s2,0(sp)
    800009b6:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009b8:	100007b7          	lui	a5,0x10000
    800009bc:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    800009be:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    800009c2:	00012517          	auipc	a0,0x12
    800009c6:	abe50513          	addi	a0,a0,-1346 # 80012480 <tx_lock>
    800009ca:	206000ef          	jal	80000bd0 <acquire>
  if (ReadReg(LSR) & LSR_TX_IDLE) {
    800009ce:	100007b7          	lui	a5,0x10000
    800009d2:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009d4:	0007c783          	lbu	a5,0(a5)
    800009d8:	0207f793          	andi	a5,a5,32
    800009dc:	e78d                	bnez	a5,80000a06 <uartintr+0x5a>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    800009de:	00012517          	auipc	a0,0x12
    800009e2:	aa250513          	addi	a0,a0,-1374 # 80012480 <tx_lock>
    800009e6:	276000ef          	jal	80000c5c <release>
  if (ReadReg(LSR) & LSR_RX_READY) {
    800009ea:	100004b7          	lui	s1,0x10000
    800009ee:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    800009f0:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    800009f4:	0004c783          	lbu	a5,0(s1)
    800009f8:	8b85                	andi	a5,a5,1
    800009fa:	c38d                	beqz	a5,80000a1c <uartintr+0x70>
    return ReadReg(RHR);
    800009fc:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80000a00:	8bbff0ef          	jal	800002ba <consoleintr>
  while (1) {
    80000a04:	bfc5                	j	800009f4 <uartintr+0x48>
    tx_busy = 0;
    80000a06:	0000a797          	auipc	a5,0xa
    80000a0a:	9807ab23          	sw	zero,-1642(a5) # 8000a39c <tx_busy>
    wakeup(&tx_chan);
    80000a0e:	0000a517          	auipc	a0,0xa
    80000a12:	98a50513          	addi	a0,a0,-1654 # 8000a398 <tx_chan>
    80000a16:	548010ef          	jal	80001f5e <wakeup>
    80000a1a:	b7d1                	j	800009de <uartintr+0x32>
  }
}
    80000a1c:	60e2                	ld	ra,24(sp)
    80000a1e:	6442                	ld	s0,16(sp)
    80000a20:	64a2                	ld	s1,8(sp)
    80000a22:	6902                	ld	s2,0(sp)
    80000a24:	6105                	addi	sp,sp,32
    80000a26:	8082                	ret

0000000080000a28 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a28:	1101                	addi	sp,sp,-32
    80000a2a:	ec06                	sd	ra,24(sp)
    80000a2c:	e822                	sd	s0,16(sp)
    80000a2e:	e426                	sd	s1,8(sp)
    80000a30:	e04a                	sd	s2,0(sp)
    80000a32:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000a34:	03451793          	slli	a5,a0,0x34
    80000a38:	e7a9                	bnez	a5,80000a82 <kfree+0x5a>
    80000a3a:	84aa                	mv	s1,a0
    80000a3c:	00023797          	auipc	a5,0x23
    80000a40:	c8c78793          	addi	a5,a5,-884 # 800236c8 <end>
    80000a44:	02f56f63          	bltu	a0,a5,80000a82 <kfree+0x5a>
    80000a48:	47c5                	li	a5,17
    80000a4a:	07ee                	slli	a5,a5,0x1b
    80000a4c:	02f57b63          	bgeu	a0,a5,80000a82 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a50:	6605                	lui	a2,0x1
    80000a52:	4585                	li	a1,1
    80000a54:	240000ef          	jal	80000c94 <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000a58:	00012917          	auipc	s2,0x12
    80000a5c:	a4090913          	addi	s2,s2,-1472 # 80012498 <kmem>
    80000a60:	854a                	mv	a0,s2
    80000a62:	16e000ef          	jal	80000bd0 <acquire>
  r->next = kmem.freelist;
    80000a66:	01893783          	ld	a5,24(s2)
    80000a6a:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a6c:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a70:	854a                	mv	a0,s2
    80000a72:	1ea000ef          	jal	80000c5c <release>
}
    80000a76:	60e2                	ld	ra,24(sp)
    80000a78:	6442                	ld	s0,16(sp)
    80000a7a:	64a2                	ld	s1,8(sp)
    80000a7c:	6902                	ld	s2,0(sp)
    80000a7e:	6105                	addi	sp,sp,32
    80000a80:	8082                	ret
    panic("kfree");
    80000a82:	00006517          	auipc	a0,0x6
    80000a86:	5b650513          	addi	a0,a0,1462 # 80007038 <etext+0x38>
    80000a8a:	d67ff0ef          	jal	800007f0 <panic>

0000000080000a8e <freerange>:
{
    80000a8e:	7179                	addi	sp,sp,-48
    80000a90:	f406                	sd	ra,40(sp)
    80000a92:	f022                	sd	s0,32(sp)
    80000a94:	ec26                	sd	s1,24(sp)
    80000a96:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000a98:	6785                	lui	a5,0x1
    80000a9a:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a9e:	00e504b3          	add	s1,a0,a4
    80000aa2:	777d                	lui	a4,0xfffff
    80000aa4:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000aa6:	94be                	add	s1,s1,a5
    80000aa8:	0295e263          	bltu	a1,s1,80000acc <freerange+0x3e>
    80000aac:	e84a                	sd	s2,16(sp)
    80000aae:	e44e                	sd	s3,8(sp)
    80000ab0:	e052                	sd	s4,0(sp)
    80000ab2:	892e                	mv	s2,a1
    kfree(p);
    80000ab4:	7a7d                	lui	s4,0xfffff
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000ab6:	6985                	lui	s3,0x1
    kfree(p);
    80000ab8:	01448533          	add	a0,s1,s4
    80000abc:	f6dff0ef          	jal	80000a28 <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    80000ac0:	94ce                	add	s1,s1,s3
    80000ac2:	fe997be3          	bgeu	s2,s1,80000ab8 <freerange+0x2a>
    80000ac6:	6942                	ld	s2,16(sp)
    80000ac8:	69a2                	ld	s3,8(sp)
    80000aca:	6a02                	ld	s4,0(sp)
}
    80000acc:	70a2                	ld	ra,40(sp)
    80000ace:	7402                	ld	s0,32(sp)
    80000ad0:	64e2                	ld	s1,24(sp)
    80000ad2:	6145                	addi	sp,sp,48
    80000ad4:	8082                	ret

0000000080000ad6 <kinit>:
{
    80000ad6:	1141                	addi	sp,sp,-16
    80000ad8:	e406                	sd	ra,8(sp)
    80000ada:	e022                	sd	s0,0(sp)
    80000adc:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000ade:	00006597          	auipc	a1,0x6
    80000ae2:	56258593          	addi	a1,a1,1378 # 80007040 <etext+0x40>
    80000ae6:	00012517          	auipc	a0,0x12
    80000aea:	9b250513          	addi	a0,a0,-1614 # 80012498 <kmem>
    80000aee:	06c000ef          	jal	80000b5a <initlock>
  freerange(end, (void *)PHYSTOP);
    80000af2:	45c5                	li	a1,17
    80000af4:	05ee                	slli	a1,a1,0x1b
    80000af6:	00023517          	auipc	a0,0x23
    80000afa:	bd250513          	addi	a0,a0,-1070 # 800236c8 <end>
    80000afe:	f91ff0ef          	jal	80000a8e <freerange>
}
    80000b02:	60a2                	ld	ra,8(sp)
    80000b04:	6402                	ld	s0,0(sp)
    80000b06:	0141                	addi	sp,sp,16
    80000b08:	8082                	ret

0000000080000b0a <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b0a:	1101                	addi	sp,sp,-32
    80000b0c:	ec06                	sd	ra,24(sp)
    80000b0e:	e822                	sd	s0,16(sp)
    80000b10:	e426                	sd	s1,8(sp)
    80000b12:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b14:	00012497          	auipc	s1,0x12
    80000b18:	98448493          	addi	s1,s1,-1660 # 80012498 <kmem>
    80000b1c:	8526                	mv	a0,s1
    80000b1e:	0b2000ef          	jal	80000bd0 <acquire>
  r = kmem.freelist;
    80000b22:	6c84                	ld	s1,24(s1)
  if (r)
    80000b24:	c485                	beqz	s1,80000b4c <kalloc+0x42>
    kmem.freelist = r->next;
    80000b26:	609c                	ld	a5,0(s1)
    80000b28:	00012517          	auipc	a0,0x12
    80000b2c:	97050513          	addi	a0,a0,-1680 # 80012498 <kmem>
    80000b30:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b32:	12a000ef          	jal	80000c5c <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    80000b36:	6605                	lui	a2,0x1
    80000b38:	4595                	li	a1,5
    80000b3a:	8526                	mv	a0,s1
    80000b3c:	158000ef          	jal	80000c94 <memset>
  return (void *)r;
}
    80000b40:	8526                	mv	a0,s1
    80000b42:	60e2                	ld	ra,24(sp)
    80000b44:	6442                	ld	s0,16(sp)
    80000b46:	64a2                	ld	s1,8(sp)
    80000b48:	6105                	addi	sp,sp,32
    80000b4a:	8082                	ret
  release(&kmem.lock);
    80000b4c:	00012517          	auipc	a0,0x12
    80000b50:	94c50513          	addi	a0,a0,-1716 # 80012498 <kmem>
    80000b54:	108000ef          	jal	80000c5c <release>
  if (r)
    80000b58:	b7e5                	j	80000b40 <kalloc+0x36>

0000000080000b5a <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b5a:	1141                	addi	sp,sp,-16
    80000b5c:	e422                	sd	s0,8(sp)
    80000b5e:	0800                	addi	s0,sp,16
  lk->name = name;
    80000b60:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b62:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b66:	00053823          	sd	zero,16(a0)
}
    80000b6a:	6422                	ld	s0,8(sp)
    80000b6c:	0141                	addi	sp,sp,16
    80000b6e:	8082                	ret

0000000080000b70 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b70:	411c                	lw	a5,0(a0)
    80000b72:	e399                	bnez	a5,80000b78 <holding+0x8>
    80000b74:	4501                	li	a0,0
  return r;
}
    80000b76:	8082                	ret
{
    80000b78:	1101                	addi	sp,sp,-32
    80000b7a:	ec06                	sd	ra,24(sp)
    80000b7c:	e822                	sd	s0,16(sp)
    80000b7e:	e426                	sd	s1,8(sp)
    80000b80:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b82:	6904                	ld	s1,16(a0)
    80000b84:	543000ef          	jal	800018c6 <mycpu>
    80000b88:	40a48533          	sub	a0,s1,a0
    80000b8c:	00153513          	seqz	a0,a0
}
    80000b90:	60e2                	ld	ra,24(sp)
    80000b92:	6442                	ld	s0,16(sp)
    80000b94:	64a2                	ld	s1,8(sp)
    80000b96:	6105                	addi	sp,sp,32
    80000b98:	8082                	ret

0000000080000b9a <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b9a:	1101                	addi	sp,sp,-32
    80000b9c:	ec06                	sd	ra,24(sp)
    80000b9e:	e822                	sd	s0,16(sp)
    80000ba0:	e426                	sd	s1,8(sp)
    80000ba2:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80000ba4:	100174f3          	csrrci	s1,sstatus,2
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80000ba8:	51f000ef          	jal	800018c6 <mycpu>
    80000bac:	5d3c                	lw	a5,120(a0)
    80000bae:	cb99                	beqz	a5,80000bc4 <push_off+0x2a>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000bb0:	517000ef          	jal	800018c6 <mycpu>
    80000bb4:	5d3c                	lw	a5,120(a0)
    80000bb6:	2785                	addiw	a5,a5,1
    80000bb8:	dd3c                	sw	a5,120(a0)
}
    80000bba:	60e2                	ld	ra,24(sp)
    80000bbc:	6442                	ld	s0,16(sp)
    80000bbe:	64a2                	ld	s1,8(sp)
    80000bc0:	6105                	addi	sp,sp,32
    80000bc2:	8082                	ret
    mycpu()->intena = old;
    80000bc4:	503000ef          	jal	800018c6 <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80000bc8:	8085                	srli	s1,s1,0x1
    80000bca:	8885                	andi	s1,s1,1
    mycpu()->intena = old;
    80000bcc:	dd64                	sw	s1,124(a0)
    80000bce:	b7cd                	j	80000bb0 <push_off+0x16>

0000000080000bd0 <acquire>:
{
    80000bd0:	1101                	addi	sp,sp,-32
    80000bd2:	ec06                	sd	ra,24(sp)
    80000bd4:	e822                	sd	s0,16(sp)
    80000bd6:	e426                	sd	s1,8(sp)
    80000bd8:	1000                	addi	s0,sp,32
    80000bda:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bdc:	fbfff0ef          	jal	80000b9a <push_off>
  if (holding(lk))
    80000be0:	8526                	mv	a0,s1
    80000be2:	f8fff0ef          	jal	80000b70 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000be6:	4705                	li	a4,1
  if (holding(lk))
    80000be8:	ed11                	bnez	a0,80000c04 <acquire+0x34>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80000bea:	87ba                	mv	a5,a4
    80000bec:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bf0:	2781                	sext.w	a5,a5
    80000bf2:	ffe5                	bnez	a5,80000bea <acquire+0x1a>
  lk->cpu = mycpu();
    80000bf4:	4d3000ef          	jal	800018c6 <mycpu>
    80000bf8:	e888                	sd	a0,16(s1)
}
    80000bfa:	60e2                	ld	ra,24(sp)
    80000bfc:	6442                	ld	s0,16(sp)
    80000bfe:	64a2                	ld	s1,8(sp)
    80000c00:	6105                	addi	sp,sp,32
    80000c02:	8082                	ret
    panic("acquire");
    80000c04:	00006517          	auipc	a0,0x6
    80000c08:	44450513          	addi	a0,a0,1092 # 80007048 <etext+0x48>
    80000c0c:	be5ff0ef          	jal	800007f0 <panic>

0000000080000c10 <pop_off>:

void
pop_off(void)
{
    80000c10:	1141                	addi	sp,sp,-16
    80000c12:	e406                	sd	ra,8(sp)
    80000c14:	e022                	sd	s0,0(sp)
    80000c16:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c18:	4af000ef          	jal	800018c6 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80000c1c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c20:	8b89                	andi	a5,a5,2
  if (intr_get())
    80000c22:	e38d                	bnez	a5,80000c44 <pop_off+0x34>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80000c24:	5d3c                	lw	a5,120(a0)
    80000c26:	02f05563          	blez	a5,80000c50 <pop_off+0x40>
    panic("pop_off");
  c->noff -= 1;
    80000c2a:	37fd                	addiw	a5,a5,-1
    80000c2c:	0007871b          	sext.w	a4,a5
    80000c30:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80000c32:	e709                	bnez	a4,80000c3c <pop_off+0x2c>
    80000c34:	5d7c                	lw	a5,124(a0)
    80000c36:	c399                	beqz	a5,80000c3c <pop_off+0x2c>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80000c38:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80000c3c:	60a2                	ld	ra,8(sp)
    80000c3e:	6402                	ld	s0,0(sp)
    80000c40:	0141                	addi	sp,sp,16
    80000c42:	8082                	ret
    panic("pop_off - interruptible");
    80000c44:	00006517          	auipc	a0,0x6
    80000c48:	40c50513          	addi	a0,a0,1036 # 80007050 <etext+0x50>
    80000c4c:	ba5ff0ef          	jal	800007f0 <panic>
    panic("pop_off");
    80000c50:	00006517          	auipc	a0,0x6
    80000c54:	41850513          	addi	a0,a0,1048 # 80007068 <etext+0x68>
    80000c58:	b99ff0ef          	jal	800007f0 <panic>

0000000080000c5c <release>:
{
    80000c5c:	1101                	addi	sp,sp,-32
    80000c5e:	ec06                	sd	ra,24(sp)
    80000c60:	e822                	sd	s0,16(sp)
    80000c62:	e426                	sd	s1,8(sp)
    80000c64:	1000                	addi	s0,sp,32
    80000c66:	84aa                	mv	s1,a0
  if (!holding(lk))
    80000c68:	f09ff0ef          	jal	80000b70 <holding>
    80000c6c:	cd11                	beqz	a0,80000c88 <release+0x2c>
  lk->cpu = 0;
    80000c6e:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80000c72:	0310000f          	fence	rw,w
    80000c76:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000c7a:	f97ff0ef          	jal	80000c10 <pop_off>
}
    80000c7e:	60e2                	ld	ra,24(sp)
    80000c80:	6442                	ld	s0,16(sp)
    80000c82:	64a2                	ld	s1,8(sp)
    80000c84:	6105                	addi	sp,sp,32
    80000c86:	8082                	ret
    panic("release");
    80000c88:	00006517          	auipc	a0,0x6
    80000c8c:	3e850513          	addi	a0,a0,1000 # 80007070 <etext+0x70>
    80000c90:	b61ff0ef          	jal	800007f0 <panic>

0000000080000c94 <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    80000c94:	1141                	addi	sp,sp,-16
    80000c96:	e422                	sd	s0,8(sp)
    80000c98:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000c9a:	ca19                	beqz	a2,80000cb0 <memset+0x1c>
    80000c9c:	87aa                	mv	a5,a0
    80000c9e:	1602                	slli	a2,a2,0x20
    80000ca0:	9201                	srli	a2,a2,0x20
    80000ca2:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000ca6:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000caa:	0785                	addi	a5,a5,1
    80000cac:	fee79de3          	bne	a5,a4,80000ca6 <memset+0x12>
  }
  return dst;
}
    80000cb0:	6422                	ld	s0,8(sp)
    80000cb2:	0141                	addi	sp,sp,16
    80000cb4:	8082                	ret

0000000080000cb6 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000cb6:	1141                	addi	sp,sp,-16
    80000cb8:	e422                	sd	s0,8(sp)
    80000cba:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    80000cbc:	ca05                	beqz	a2,80000cec <memcmp+0x36>
    80000cbe:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000cc2:	1682                	slli	a3,a3,0x20
    80000cc4:	9281                	srli	a3,a3,0x20
    80000cc6:	0685                	addi	a3,a3,1
    80000cc8:	96aa                	add	a3,a3,a0
    if (*s1 != *s2)
    80000cca:	00054783          	lbu	a5,0(a0)
    80000cce:	0005c703          	lbu	a4,0(a1)
    80000cd2:	00e79863          	bne	a5,a4,80000ce2 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000cd6:	0505                	addi	a0,a0,1
    80000cd8:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    80000cda:	fed518e3          	bne	a0,a3,80000cca <memcmp+0x14>
  }

  return 0;
    80000cde:	4501                	li	a0,0
    80000ce0:	a019                	j	80000ce6 <memcmp+0x30>
      return *s1 - *s2;
    80000ce2:	40e7853b          	subw	a0,a5,a4
}
    80000ce6:	6422                	ld	s0,8(sp)
    80000ce8:	0141                	addi	sp,sp,16
    80000cea:	8082                	ret
  return 0;
    80000cec:	4501                	li	a0,0
    80000cee:	bfe5                	j	80000ce6 <memcmp+0x30>

0000000080000cf0 <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    80000cf0:	1141                	addi	sp,sp,-16
    80000cf2:	e422                	sd	s0,8(sp)
    80000cf4:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    80000cf6:	c205                	beqz	a2,80000d16 <memmove+0x26>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    80000cf8:	02a5e263          	bltu	a1,a0,80000d1c <memmove+0x2c>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    80000cfc:	1602                	slli	a2,a2,0x20
    80000cfe:	9201                	srli	a2,a2,0x20
    80000d00:	00c587b3          	add	a5,a1,a2
{
    80000d04:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d06:	0585                	addi	a1,a1,1
    80000d08:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdb939>
    80000d0a:	fff5c683          	lbu	a3,-1(a1)
    80000d0e:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    80000d12:	feb79ae3          	bne	a5,a1,80000d06 <memmove+0x16>

  return dst;
}
    80000d16:	6422                	ld	s0,8(sp)
    80000d18:	0141                	addi	sp,sp,16
    80000d1a:	8082                	ret
  if (s < d && s + n > d) {
    80000d1c:	02061693          	slli	a3,a2,0x20
    80000d20:	9281                	srli	a3,a3,0x20
    80000d22:	00d58733          	add	a4,a1,a3
    80000d26:	fce57be3          	bgeu	a0,a4,80000cfc <memmove+0xc>
    d += n;
    80000d2a:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    80000d2c:	fff6079b          	addiw	a5,a2,-1
    80000d30:	1782                	slli	a5,a5,0x20
    80000d32:	9381                	srli	a5,a5,0x20
    80000d34:	fff7c793          	not	a5,a5
    80000d38:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d3a:	177d                	addi	a4,a4,-1
    80000d3c:	16fd                	addi	a3,a3,-1
    80000d3e:	00074603          	lbu	a2,0(a4)
    80000d42:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000d46:	fef71ae3          	bne	a4,a5,80000d3a <memmove+0x4a>
    80000d4a:	b7f1                	j	80000d16 <memmove+0x26>

0000000080000d4c <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    80000d4c:	1141                	addi	sp,sp,-16
    80000d4e:	e406                	sd	ra,8(sp)
    80000d50:	e022                	sd	s0,0(sp)
    80000d52:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000d54:	f9dff0ef          	jal	80000cf0 <memmove>
}
    80000d58:	60a2                	ld	ra,8(sp)
    80000d5a:	6402                	ld	s0,0(sp)
    80000d5c:	0141                	addi	sp,sp,16
    80000d5e:	8082                	ret

0000000080000d60 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d60:	1141                	addi	sp,sp,-16
    80000d62:	e422                	sd	s0,8(sp)
    80000d64:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000d66:	ce11                	beqz	a2,80000d82 <strncmp+0x22>
    80000d68:	00054783          	lbu	a5,0(a0)
    80000d6c:	cf89                	beqz	a5,80000d86 <strncmp+0x26>
    80000d6e:	0005c703          	lbu	a4,0(a1)
    80000d72:	00f71a63          	bne	a4,a5,80000d86 <strncmp+0x26>
    n--, p++, q++;
    80000d76:	367d                	addiw	a2,a2,-1
    80000d78:	0505                	addi	a0,a0,1
    80000d7a:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000d7c:	f675                	bnez	a2,80000d68 <strncmp+0x8>
  if (n == 0)
    return 0;
    80000d7e:	4501                	li	a0,0
    80000d80:	a801                	j	80000d90 <strncmp+0x30>
    80000d82:	4501                	li	a0,0
    80000d84:	a031                	j	80000d90 <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000d86:	00054503          	lbu	a0,0(a0)
    80000d8a:	0005c783          	lbu	a5,0(a1)
    80000d8e:	9d1d                	subw	a0,a0,a5
}
    80000d90:	6422                	ld	s0,8(sp)
    80000d92:	0141                	addi	sp,sp,16
    80000d94:	8082                	ret

0000000080000d96 <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000d96:	1141                	addi	sp,sp,-16
    80000d98:	e422                	sd	s0,8(sp)
    80000d9a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000d9c:	87aa                	mv	a5,a0
    80000d9e:	86b2                	mv	a3,a2
    80000da0:	367d                	addiw	a2,a2,-1
    80000da2:	02d05563          	blez	a3,80000dcc <strncpy+0x36>
    80000da6:	0785                	addi	a5,a5,1
    80000da8:	0005c703          	lbu	a4,0(a1)
    80000dac:	fee78fa3          	sb	a4,-1(a5)
    80000db0:	0585                	addi	a1,a1,1
    80000db2:	f775                	bnez	a4,80000d9e <strncpy+0x8>
    ;
  while (n-- > 0)
    80000db4:	873e                	mv	a4,a5
    80000db6:	9fb5                	addw	a5,a5,a3
    80000db8:	37fd                	addiw	a5,a5,-1
    80000dba:	00c05963          	blez	a2,80000dcc <strncpy+0x36>
    *s++ = 0;
    80000dbe:	0705                	addi	a4,a4,1
    80000dc0:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000dc4:	40e786bb          	subw	a3,a5,a4
    80000dc8:	fed04be3          	bgtz	a3,80000dbe <strncpy+0x28>
  return os;
}
    80000dcc:	6422                	ld	s0,8(sp)
    80000dce:	0141                	addi	sp,sp,16
    80000dd0:	8082                	ret

0000000080000dd2 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    80000dd2:	1141                	addi	sp,sp,-16
    80000dd4:	e422                	sd	s0,8(sp)
    80000dd6:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    80000dd8:	02c05363          	blez	a2,80000dfe <safestrcpy+0x2c>
    80000ddc:	fff6069b          	addiw	a3,a2,-1
    80000de0:	1682                	slli	a3,a3,0x20
    80000de2:	9281                	srli	a3,a3,0x20
    80000de4:	96ae                	add	a3,a3,a1
    80000de6:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    80000de8:	00d58963          	beq	a1,a3,80000dfa <safestrcpy+0x28>
    80000dec:	0585                	addi	a1,a1,1
    80000dee:	0785                	addi	a5,a5,1
    80000df0:	fff5c703          	lbu	a4,-1(a1)
    80000df4:	fee78fa3          	sb	a4,-1(a5)
    80000df8:	fb65                	bnez	a4,80000de8 <safestrcpy+0x16>
    ;
  *s = 0;
    80000dfa:	00078023          	sb	zero,0(a5)
  return os;
}
    80000dfe:	6422                	ld	s0,8(sp)
    80000e00:	0141                	addi	sp,sp,16
    80000e02:	8082                	ret

0000000080000e04 <strlen>:

int
strlen(const char *s)
{
    80000e04:	1141                	addi	sp,sp,-16
    80000e06:	e422                	sd	s0,8(sp)
    80000e08:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    80000e0a:	00054783          	lbu	a5,0(a0)
    80000e0e:	cf91                	beqz	a5,80000e2a <strlen+0x26>
    80000e10:	0505                	addi	a0,a0,1
    80000e12:	87aa                	mv	a5,a0
    80000e14:	86be                	mv	a3,a5
    80000e16:	0785                	addi	a5,a5,1
    80000e18:	fff7c703          	lbu	a4,-1(a5)
    80000e1c:	ff65                	bnez	a4,80000e14 <strlen+0x10>
    80000e1e:	40a6853b          	subw	a0,a3,a0
    80000e22:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000e24:	6422                	ld	s0,8(sp)
    80000e26:	0141                	addi	sp,sp,16
    80000e28:	8082                	ret
  for (n = 0; s[n]; n++)
    80000e2a:	4501                	li	a0,0
    80000e2c:	bfe5                	j	80000e24 <strlen+0x20>

0000000080000e2e <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e2e:	1141                	addi	sp,sp,-16
    80000e30:	e406                	sd	ra,8(sp)
    80000e32:	e022                	sd	s0,0(sp)
    80000e34:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000e36:	281000ef          	jal	800018b6 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000e3a:	00009717          	auipc	a4,0x9
    80000e3e:	56670713          	addi	a4,a4,1382 # 8000a3a0 <started>
  if (cpuid() == 0) {
    80000e42:	c51d                	beqz	a0,80000e70 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000e44:	431c                	lw	a5,0(a4)
    80000e46:	0230000f          	fence	r,rw
    80000e4a:	2781                	sext.w	a5,a5
    80000e4c:	dfe5                	beqz	a5,80000e44 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000e4e:	269000ef          	jal	800018b6 <cpuid>
    80000e52:	85aa                	mv	a1,a0
    80000e54:	00006517          	auipc	a0,0x6
    80000e58:	24450513          	addi	a0,a0,580 # 80007098 <etext+0x98>
    80000e5c:	eaeff0ef          	jal	8000050a <printk>
    kvminithart();  // turn on paging
    80000e60:	082000ef          	jal	80000ee2 <kvminithart>
    trapinithart(); // install kernel trap vector
    80000e64:	5ec010ef          	jal	80002450 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000e68:	7e0040ef          	jal	80005648 <plicinithart>
  }

  scheduler();
    80000e6c:	6ed000ef          	jal	80001d58 <scheduler>
    consoleinit();
    80000e70:	dc4ff0ef          	jal	80000434 <consoleinit>
    printkinit();
    80000e74:	9b9ff0ef          	jal	8000082c <printkinit>
    printk("\n");
    80000e78:	00006517          	auipc	a0,0x6
    80000e7c:	20050513          	addi	a0,a0,512 # 80007078 <etext+0x78>
    80000e80:	e8aff0ef          	jal	8000050a <printk>
    printk("xv6 kernel is booting\n");
    80000e84:	00006517          	auipc	a0,0x6
    80000e88:	1fc50513          	addi	a0,a0,508 # 80007080 <etext+0x80>
    80000e8c:	e7eff0ef          	jal	8000050a <printk>
    printk("\n");
    80000e90:	00006517          	auipc	a0,0x6
    80000e94:	1e850513          	addi	a0,a0,488 # 80007078 <etext+0x78>
    80000e98:	e72ff0ef          	jal	8000050a <printk>
    kinit();            // physical page allocator
    80000e9c:	c3bff0ef          	jal	80000ad6 <kinit>
    kvminit();          // create kernel page table
    80000ea0:	2cc000ef          	jal	8000116c <kvminit>
    kvminithart();      // turn on paging
    80000ea4:	03e000ef          	jal	80000ee2 <kvminithart>
    procinit();         // process table
    80000ea8:	159000ef          	jal	80001800 <procinit>
    trapinit();         // trap vectors
    80000eac:	580010ef          	jal	8000242c <trapinit>
    trapinithart();     // install kernel trap vector
    80000eb0:	5a0010ef          	jal	80002450 <trapinithart>
    plicinit();         // set up interrupt controller
    80000eb4:	77a040ef          	jal	8000562e <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000eb8:	790040ef          	jal	80005648 <plicinithart>
    binit();            // buffer cache
    80000ebc:	487010ef          	jal	80002b42 <binit>
    iinit();            // inode table
    80000ec0:	20c020ef          	jal	800030cc <iinit>
    fileinit();         // file table
    80000ec4:	1fe030ef          	jal	800040c2 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000ec8:	079040ef          	jal	80005740 <virtio_disk_init>
    userinit();         // first user process
    80000ecc:	4d9000ef          	jal	80001ba4 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    80000ed0:	00009797          	auipc	a5,0x9
    80000ed4:	4d078793          	addi	a5,a5,1232 # 8000a3a0 <started>
    80000ed8:	4705                	li	a4,1
    80000eda:	0310000f          	fence	rw,w
    80000ede:	c398                	sw	a4,0(a5)
    80000ee0:	b771                	j	80000e6c <main+0x3e>

0000000080000ee2 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000ee2:	1141                	addi	sp,sp,-16
    80000ee4:	e422                	sd	s0,8(sp)
    80000ee6:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000ee8:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000eec:	00009797          	auipc	a5,0x9
    80000ef0:	4bc7b783          	ld	a5,1212(a5) # 8000a3a8 <kernel_pagetable>
    80000ef4:	83b1                	srli	a5,a5,0xc
    80000ef6:	577d                	li	a4,-1
    80000ef8:	177e                	slli	a4,a4,0x3f
    80000efa:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    80000efc:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    80000f00:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f04:	6422                	ld	s0,8(sp)
    80000f06:	0141                	addi	sp,sp,16
    80000f08:	8082                	ret

0000000080000f0a <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f0a:	7139                	addi	sp,sp,-64
    80000f0c:	fc06                	sd	ra,56(sp)
    80000f0e:	f822                	sd	s0,48(sp)
    80000f10:	f426                	sd	s1,40(sp)
    80000f12:	f04a                	sd	s2,32(sp)
    80000f14:	ec4e                	sd	s3,24(sp)
    80000f16:	e852                	sd	s4,16(sp)
    80000f18:	e456                	sd	s5,8(sp)
    80000f1a:	e05a                	sd	s6,0(sp)
    80000f1c:	0080                	addi	s0,sp,64
    80000f1e:	84aa                	mv	s1,a0
    80000f20:	89ae                	mv	s3,a1
    80000f22:	8ab2                	mv	s5,a2
  if (va >= MAXVA)
    80000f24:	57fd                	li	a5,-1
    80000f26:	83e9                	srli	a5,a5,0x1a
    80000f28:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000f2a:	4b31                	li	s6,12
  if (va >= MAXVA)
    80000f2c:	02b7fc63          	bgeu	a5,a1,80000f64 <walk+0x5a>
    panic("walk");
    80000f30:	00006517          	auipc	a0,0x6
    80000f34:	18050513          	addi	a0,a0,384 # 800070b0 <etext+0xb0>
    80000f38:	8b9ff0ef          	jal	800007f0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if (*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80000f3c:	060a8263          	beqz	s5,80000fa0 <walk+0x96>
    80000f40:	bcbff0ef          	jal	80000b0a <kalloc>
    80000f44:	84aa                	mv	s1,a0
    80000f46:	c139                	beqz	a0,80000f8c <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f48:	6605                	lui	a2,0x1
    80000f4a:	4581                	li	a1,0
    80000f4c:	d49ff0ef          	jal	80000c94 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f50:	00c4d793          	srli	a5,s1,0xc
    80000f54:	07aa                	slli	a5,a5,0xa
    80000f56:	0017e793          	ori	a5,a5,1
    80000f5a:	00f93023          	sd	a5,0(s2)
  for (int level = 2; level > 0; level--) {
    80000f5e:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdb92f>
    80000f60:	036a0063          	beq	s4,s6,80000f80 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f64:	0149d933          	srl	s2,s3,s4
    80000f68:	1ff97913          	andi	s2,s2,511
    80000f6c:	090e                	slli	s2,s2,0x3
    80000f6e:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000f70:	00093483          	ld	s1,0(s2)
    80000f74:	0014f793          	andi	a5,s1,1
    80000f78:	d3f1                	beqz	a5,80000f3c <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000f7a:	80a9                	srli	s1,s1,0xa
    80000f7c:	04b2                	slli	s1,s1,0xc
    80000f7e:	b7c5                	j	80000f5e <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000f80:	00c9d513          	srli	a0,s3,0xc
    80000f84:	1ff57513          	andi	a0,a0,511
    80000f88:	050e                	slli	a0,a0,0x3
    80000f8a:	9526                	add	a0,a0,s1
}
    80000f8c:	70e2                	ld	ra,56(sp)
    80000f8e:	7442                	ld	s0,48(sp)
    80000f90:	74a2                	ld	s1,40(sp)
    80000f92:	7902                	ld	s2,32(sp)
    80000f94:	69e2                	ld	s3,24(sp)
    80000f96:	6a42                	ld	s4,16(sp)
    80000f98:	6aa2                	ld	s5,8(sp)
    80000f9a:	6b02                	ld	s6,0(sp)
    80000f9c:	6121                	addi	sp,sp,64
    80000f9e:	8082                	ret
        return 0;
    80000fa0:	4501                	li	a0,0
    80000fa2:	b7ed                	j	80000f8c <walk+0x82>

0000000080000fa4 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    80000fa4:	57fd                	li	a5,-1
    80000fa6:	83e9                	srli	a5,a5,0x1a
    80000fa8:	00b7f463          	bgeu	a5,a1,80000fb0 <walkaddr+0xc>
    return 0;
    80000fac:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000fae:	8082                	ret
{
    80000fb0:	1141                	addi	sp,sp,-16
    80000fb2:	e406                	sd	ra,8(sp)
    80000fb4:	e022                	sd	s0,0(sp)
    80000fb6:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000fb8:	4601                	li	a2,0
    80000fba:	f51ff0ef          	jal	80000f0a <walk>
  if (pte == 0)
    80000fbe:	c105                	beqz	a0,80000fde <walkaddr+0x3a>
  if ((*pte & PTE_V) == 0)
    80000fc0:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80000fc2:	0117f693          	andi	a3,a5,17
    80000fc6:	4745                	li	a4,17
    return 0;
    80000fc8:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    80000fca:	00e68663          	beq	a3,a4,80000fd6 <walkaddr+0x32>
}
    80000fce:	60a2                	ld	ra,8(sp)
    80000fd0:	6402                	ld	s0,0(sp)
    80000fd2:	0141                	addi	sp,sp,16
    80000fd4:	8082                	ret
  pa = PTE2PA(*pte);
    80000fd6:	83a9                	srli	a5,a5,0xa
    80000fd8:	00c79513          	slli	a0,a5,0xc
  return pa;
    80000fdc:	bfcd                	j	80000fce <walkaddr+0x2a>
    return 0;
    80000fde:	4501                	li	a0,0
    80000fe0:	b7fd                	j	80000fce <walkaddr+0x2a>

0000000080000fe2 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80000fe2:	715d                	addi	sp,sp,-80
    80000fe4:	e486                	sd	ra,72(sp)
    80000fe6:	e0a2                	sd	s0,64(sp)
    80000fe8:	fc26                	sd	s1,56(sp)
    80000fea:	f84a                	sd	s2,48(sp)
    80000fec:	f44e                	sd	s3,40(sp)
    80000fee:	f052                	sd	s4,32(sp)
    80000ff0:	ec56                	sd	s5,24(sp)
    80000ff2:	e85a                	sd	s6,16(sp)
    80000ff4:	e45e                	sd	s7,8(sp)
    80000ff6:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80000ff8:	03459793          	slli	a5,a1,0x34
    80000ffc:	e7a9                	bnez	a5,80001046 <mappages+0x64>
    80000ffe:	8aaa                	mv	s5,a0
    80001000:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    80001002:	03461793          	slli	a5,a2,0x34
    80001006:	e7b1                	bnez	a5,80001052 <mappages+0x70>
    panic("mappages: size not aligned");

  if (size == 0)
    80001008:	ca39                	beqz	a2,8000105e <mappages+0x7c>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    8000100a:	77fd                	lui	a5,0xfffff
    8000100c:	963e                	add	a2,a2,a5
    8000100e:	00b609b3          	add	s3,a2,a1
  a = va;
    80001012:	892e                	mv	s2,a1
    80001014:	40b68a33          	sub	s4,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    80001018:	6b85                	lui	s7,0x1
    8000101a:	014904b3          	add	s1,s2,s4
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000101e:	4605                	li	a2,1
    80001020:	85ca                	mv	a1,s2
    80001022:	8556                	mv	a0,s5
    80001024:	ee7ff0ef          	jal	80000f0a <walk>
    80001028:	c539                	beqz	a0,80001076 <mappages+0x94>
    if (*pte & PTE_V)
    8000102a:	611c                	ld	a5,0(a0)
    8000102c:	8b85                	andi	a5,a5,1
    8000102e:	ef95                	bnez	a5,8000106a <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001030:	80b1                	srli	s1,s1,0xc
    80001032:	04aa                	slli	s1,s1,0xa
    80001034:	0164e4b3          	or	s1,s1,s6
    80001038:	0014e493          	ori	s1,s1,1
    8000103c:	e104                	sd	s1,0(a0)
    if (a == last)
    8000103e:	05390863          	beq	s2,s3,8000108e <mappages+0xac>
    a += PGSIZE;
    80001042:	995e                	add	s2,s2,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001044:	bfd9                	j	8000101a <mappages+0x38>
    panic("mappages: va not aligned");
    80001046:	00006517          	auipc	a0,0x6
    8000104a:	07250513          	addi	a0,a0,114 # 800070b8 <etext+0xb8>
    8000104e:	fa2ff0ef          	jal	800007f0 <panic>
    panic("mappages: size not aligned");
    80001052:	00006517          	auipc	a0,0x6
    80001056:	08650513          	addi	a0,a0,134 # 800070d8 <etext+0xd8>
    8000105a:	f96ff0ef          	jal	800007f0 <panic>
    panic("mappages: size");
    8000105e:	00006517          	auipc	a0,0x6
    80001062:	09a50513          	addi	a0,a0,154 # 800070f8 <etext+0xf8>
    80001066:	f8aff0ef          	jal	800007f0 <panic>
      panic("mappages: remap");
    8000106a:	00006517          	auipc	a0,0x6
    8000106e:	09e50513          	addi	a0,a0,158 # 80007108 <etext+0x108>
    80001072:	f7eff0ef          	jal	800007f0 <panic>
      return -1;
    80001076:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001078:	60a6                	ld	ra,72(sp)
    8000107a:	6406                	ld	s0,64(sp)
    8000107c:	74e2                	ld	s1,56(sp)
    8000107e:	7942                	ld	s2,48(sp)
    80001080:	79a2                	ld	s3,40(sp)
    80001082:	7a02                	ld	s4,32(sp)
    80001084:	6ae2                	ld	s5,24(sp)
    80001086:	6b42                	ld	s6,16(sp)
    80001088:	6ba2                	ld	s7,8(sp)
    8000108a:	6161                	addi	sp,sp,80
    8000108c:	8082                	ret
  return 0;
    8000108e:	4501                	li	a0,0
    80001090:	b7e5                	j	80001078 <mappages+0x96>

0000000080001092 <kvmmap>:
{
    80001092:	1141                	addi	sp,sp,-16
    80001094:	e406                	sd	ra,8(sp)
    80001096:	e022                	sd	s0,0(sp)
    80001098:	0800                	addi	s0,sp,16
    8000109a:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    8000109c:	86b2                	mv	a3,a2
    8000109e:	863e                	mv	a2,a5
    800010a0:	f43ff0ef          	jal	80000fe2 <mappages>
    800010a4:	e509                	bnez	a0,800010ae <kvmmap+0x1c>
}
    800010a6:	60a2                	ld	ra,8(sp)
    800010a8:	6402                	ld	s0,0(sp)
    800010aa:	0141                	addi	sp,sp,16
    800010ac:	8082                	ret
    panic("kvmmap");
    800010ae:	00006517          	auipc	a0,0x6
    800010b2:	06a50513          	addi	a0,a0,106 # 80007118 <etext+0x118>
    800010b6:	f3aff0ef          	jal	800007f0 <panic>

00000000800010ba <kvmmake>:
{
    800010ba:	1101                	addi	sp,sp,-32
    800010bc:	ec06                	sd	ra,24(sp)
    800010be:	e822                	sd	s0,16(sp)
    800010c0:	e426                	sd	s1,8(sp)
    800010c2:	e04a                	sd	s2,0(sp)
    800010c4:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    800010c6:	a45ff0ef          	jal	80000b0a <kalloc>
    800010ca:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010cc:	6605                	lui	a2,0x1
    800010ce:	4581                	li	a1,0
    800010d0:	bc5ff0ef          	jal	80000c94 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010d4:	4719                	li	a4,6
    800010d6:	6685                	lui	a3,0x1
    800010d8:	10000637          	lui	a2,0x10000
    800010dc:	100005b7          	lui	a1,0x10000
    800010e0:	8526                	mv	a0,s1
    800010e2:	fb1ff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800010e6:	4719                	li	a4,6
    800010e8:	6685                	lui	a3,0x1
    800010ea:	10001637          	lui	a2,0x10001
    800010ee:	100015b7          	lui	a1,0x10001
    800010f2:	8526                	mv	a0,s1
    800010f4:	f9fff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800010f8:	4719                	li	a4,6
    800010fa:	040006b7          	lui	a3,0x4000
    800010fe:	0c000637          	lui	a2,0xc000
    80001102:	0c0005b7          	lui	a1,0xc000
    80001106:	8526                	mv	a0,s1
    80001108:	f8bff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    8000110c:	00006917          	auipc	s2,0x6
    80001110:	ef490913          	addi	s2,s2,-268 # 80007000 <etext>
    80001114:	4729                	li	a4,10
    80001116:	80006697          	auipc	a3,0x80006
    8000111a:	eea68693          	addi	a3,a3,-278 # 7000 <_entry-0x7fff9000>
    8000111e:	4605                	li	a2,1
    80001120:	067e                	slli	a2,a2,0x1f
    80001122:	85b2                	mv	a1,a2
    80001124:	8526                	mv	a0,s1
    80001126:	f6dff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    8000112a:	46c5                	li	a3,17
    8000112c:	06ee                	slli	a3,a3,0x1b
    8000112e:	4719                	li	a4,6
    80001130:	412686b3          	sub	a3,a3,s2
    80001134:	864a                	mv	a2,s2
    80001136:	85ca                	mv	a1,s2
    80001138:	8526                	mv	a0,s1
    8000113a:	f59ff0ef          	jal	80001092 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000113e:	4729                	li	a4,10
    80001140:	6685                	lui	a3,0x1
    80001142:	00005617          	auipc	a2,0x5
    80001146:	ebe60613          	addi	a2,a2,-322 # 80006000 <_trampoline>
    8000114a:	040005b7          	lui	a1,0x4000
    8000114e:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001150:	05b2                	slli	a1,a1,0xc
    80001152:	8526                	mv	a0,s1
    80001154:	f3fff0ef          	jal	80001092 <kvmmap>
  proc_mapstacks(kpgtbl);
    80001158:	8526                	mv	a0,s1
    8000115a:	60e000ef          	jal	80001768 <proc_mapstacks>
}
    8000115e:	8526                	mv	a0,s1
    80001160:	60e2                	ld	ra,24(sp)
    80001162:	6442                	ld	s0,16(sp)
    80001164:	64a2                	ld	s1,8(sp)
    80001166:	6902                	ld	s2,0(sp)
    80001168:	6105                	addi	sp,sp,32
    8000116a:	8082                	ret

000000008000116c <kvminit>:
{
    8000116c:	1141                	addi	sp,sp,-16
    8000116e:	e406                	sd	ra,8(sp)
    80001170:	e022                	sd	s0,0(sp)
    80001172:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001174:	f47ff0ef          	jal	800010ba <kvmmake>
    80001178:	00009797          	auipc	a5,0x9
    8000117c:	22a7b823          	sd	a0,560(a5) # 8000a3a8 <kernel_pagetable>
}
    80001180:	60a2                	ld	ra,8(sp)
    80001182:	6402                	ld	s0,0(sp)
    80001184:	0141                	addi	sp,sp,16
    80001186:	8082                	ret

0000000080001188 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001188:	1101                	addi	sp,sp,-32
    8000118a:	ec06                	sd	ra,24(sp)
    8000118c:	e822                	sd	s0,16(sp)
    8000118e:	e426                	sd	s1,8(sp)
    80001190:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80001192:	979ff0ef          	jal	80000b0a <kalloc>
    80001196:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001198:	c509                	beqz	a0,800011a2 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000119a:	6605                	lui	a2,0x1
    8000119c:	4581                	li	a1,0
    8000119e:	af7ff0ef          	jal	80000c94 <memset>
  return pagetable;
}
    800011a2:	8526                	mv	a0,s1
    800011a4:	60e2                	ld	ra,24(sp)
    800011a6:	6442                	ld	s0,16(sp)
    800011a8:	64a2                	ld	s1,8(sp)
    800011aa:	6105                	addi	sp,sp,32
    800011ac:	8082                	ret

00000000800011ae <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800011ae:	7139                	addi	sp,sp,-64
    800011b0:	fc06                	sd	ra,56(sp)
    800011b2:	f822                	sd	s0,48(sp)
    800011b4:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    800011b6:	03459793          	slli	a5,a1,0x34
    800011ba:	e38d                	bnez	a5,800011dc <uvmunmap+0x2e>
    800011bc:	f04a                	sd	s2,32(sp)
    800011be:	ec4e                	sd	s3,24(sp)
    800011c0:	e852                	sd	s4,16(sp)
    800011c2:	e456                	sd	s5,8(sp)
    800011c4:	e05a                	sd	s6,0(sp)
    800011c6:	8a2a                	mv	s4,a0
    800011c8:	892e                	mv	s2,a1
    800011ca:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800011cc:	0632                	slli	a2,a2,0xc
    800011ce:	00b609b3          	add	s3,a2,a1
    800011d2:	6b05                	lui	s6,0x1
    800011d4:	0535f963          	bgeu	a1,s3,80001226 <uvmunmap+0x78>
    800011d8:	f426                	sd	s1,40(sp)
    800011da:	a015                	j	800011fe <uvmunmap+0x50>
    800011dc:	f426                	sd	s1,40(sp)
    800011de:	f04a                	sd	s2,32(sp)
    800011e0:	ec4e                	sd	s3,24(sp)
    800011e2:	e852                	sd	s4,16(sp)
    800011e4:	e456                	sd	s5,8(sp)
    800011e6:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800011e8:	00006517          	auipc	a0,0x6
    800011ec:	f3850513          	addi	a0,a0,-200 # 80007120 <etext+0x120>
    800011f0:	e00ff0ef          	jal	800007f0 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    800011f4:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800011f8:	995a                	add	s2,s2,s6
    800011fa:	03397563          	bgeu	s2,s3,80001224 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800011fe:	4601                	li	a2,0
    80001200:	85ca                	mv	a1,s2
    80001202:	8552                	mv	a0,s4
    80001204:	d07ff0ef          	jal	80000f0a <walk>
    80001208:	84aa                	mv	s1,a0
    8000120a:	d57d                	beqz	a0,800011f8 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    8000120c:	611c                	ld	a5,0(a0)
    8000120e:	0017f713          	andi	a4,a5,1
    80001212:	d37d                	beqz	a4,800011f8 <uvmunmap+0x4a>
    if (do_free) {
    80001214:	fe0a80e3          	beqz	s5,800011f4 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001218:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    8000121a:	00c79513          	slli	a0,a5,0xc
    8000121e:	80bff0ef          	jal	80000a28 <kfree>
    80001222:	bfc9                	j	800011f4 <uvmunmap+0x46>
    80001224:	74a2                	ld	s1,40(sp)
    80001226:	7902                	ld	s2,32(sp)
    80001228:	69e2                	ld	s3,24(sp)
    8000122a:	6a42                	ld	s4,16(sp)
    8000122c:	6aa2                	ld	s5,8(sp)
    8000122e:	6b02                	ld	s6,0(sp)
  }
}
    80001230:	70e2                	ld	ra,56(sp)
    80001232:	7442                	ld	s0,48(sp)
    80001234:	6121                	addi	sp,sp,64
    80001236:	8082                	ret

0000000080001238 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001238:	1101                	addi	sp,sp,-32
    8000123a:	ec06                	sd	ra,24(sp)
    8000123c:	e822                	sd	s0,16(sp)
    8000123e:	e426                	sd	s1,8(sp)
    80001240:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    80001242:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    80001244:	00b67d63          	bgeu	a2,a1,8000125e <uvmdealloc+0x26>
    80001248:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    8000124a:	6785                	lui	a5,0x1
    8000124c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000124e:	00f60733          	add	a4,a2,a5
    80001252:	76fd                	lui	a3,0xfffff
    80001254:	8f75                	and	a4,a4,a3
    80001256:	97ae                	add	a5,a5,a1
    80001258:	8ff5                	and	a5,a5,a3
    8000125a:	00f76863          	bltu	a4,a5,8000126a <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    8000125e:	8526                	mv	a0,s1
    80001260:	60e2                	ld	ra,24(sp)
    80001262:	6442                	ld	s0,16(sp)
    80001264:	64a2                	ld	s1,8(sp)
    80001266:	6105                	addi	sp,sp,32
    80001268:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    8000126a:	8f99                	sub	a5,a5,a4
    8000126c:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000126e:	4685                	li	a3,1
    80001270:	0007861b          	sext.w	a2,a5
    80001274:	85ba                	mv	a1,a4
    80001276:	f39ff0ef          	jal	800011ae <uvmunmap>
    8000127a:	b7d5                	j	8000125e <uvmdealloc+0x26>

000000008000127c <uvmalloc>:
  if (newsz < oldsz)
    8000127c:	08b66f63          	bltu	a2,a1,8000131a <uvmalloc+0x9e>
{
    80001280:	7139                	addi	sp,sp,-64
    80001282:	fc06                	sd	ra,56(sp)
    80001284:	f822                	sd	s0,48(sp)
    80001286:	ec4e                	sd	s3,24(sp)
    80001288:	e852                	sd	s4,16(sp)
    8000128a:	e456                	sd	s5,8(sp)
    8000128c:	0080                	addi	s0,sp,64
    8000128e:	8aaa                	mv	s5,a0
    80001290:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001292:	6785                	lui	a5,0x1
    80001294:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001296:	95be                	add	a1,a1,a5
    80001298:	77fd                	lui	a5,0xfffff
    8000129a:	00f5f9b3          	and	s3,a1,a5
  for (a = oldsz; a < newsz; a += PGSIZE) {
    8000129e:	08c9f063          	bgeu	s3,a2,8000131e <uvmalloc+0xa2>
    800012a2:	f426                	sd	s1,40(sp)
    800012a4:	f04a                	sd	s2,32(sp)
    800012a6:	e05a                	sd	s6,0(sp)
    800012a8:	894e                	mv	s2,s3
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800012aa:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800012ae:	85dff0ef          	jal	80000b0a <kalloc>
    800012b2:	84aa                	mv	s1,a0
    if (mem == 0) {
    800012b4:	c515                	beqz	a0,800012e0 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    800012b6:	6605                	lui	a2,0x1
    800012b8:	4581                	li	a1,0
    800012ba:	9dbff0ef          	jal	80000c94 <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800012be:	875a                	mv	a4,s6
    800012c0:	86a6                	mv	a3,s1
    800012c2:	6605                	lui	a2,0x1
    800012c4:	85ca                	mv	a1,s2
    800012c6:	8556                	mv	a0,s5
    800012c8:	d1bff0ef          	jal	80000fe2 <mappages>
    800012cc:	e915                	bnez	a0,80001300 <uvmalloc+0x84>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800012ce:	6785                	lui	a5,0x1
    800012d0:	993e                	add	s2,s2,a5
    800012d2:	fd496ee3          	bltu	s2,s4,800012ae <uvmalloc+0x32>
  return newsz;
    800012d6:	8552                	mv	a0,s4
    800012d8:	74a2                	ld	s1,40(sp)
    800012da:	7902                	ld	s2,32(sp)
    800012dc:	6b02                	ld	s6,0(sp)
    800012de:	a811                	j	800012f2 <uvmalloc+0x76>
      uvmdealloc(pagetable, a, oldsz);
    800012e0:	864e                	mv	a2,s3
    800012e2:	85ca                	mv	a1,s2
    800012e4:	8556                	mv	a0,s5
    800012e6:	f53ff0ef          	jal	80001238 <uvmdealloc>
      return 0;
    800012ea:	4501                	li	a0,0
    800012ec:	74a2                	ld	s1,40(sp)
    800012ee:	7902                	ld	s2,32(sp)
    800012f0:	6b02                	ld	s6,0(sp)
}
    800012f2:	70e2                	ld	ra,56(sp)
    800012f4:	7442                	ld	s0,48(sp)
    800012f6:	69e2                	ld	s3,24(sp)
    800012f8:	6a42                	ld	s4,16(sp)
    800012fa:	6aa2                	ld	s5,8(sp)
    800012fc:	6121                	addi	sp,sp,64
    800012fe:	8082                	ret
      kfree(mem);
    80001300:	8526                	mv	a0,s1
    80001302:	f26ff0ef          	jal	80000a28 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001306:	864e                	mv	a2,s3
    80001308:	85ca                	mv	a1,s2
    8000130a:	8556                	mv	a0,s5
    8000130c:	f2dff0ef          	jal	80001238 <uvmdealloc>
      return 0;
    80001310:	4501                	li	a0,0
    80001312:	74a2                	ld	s1,40(sp)
    80001314:	7902                	ld	s2,32(sp)
    80001316:	6b02                	ld	s6,0(sp)
    80001318:	bfe9                	j	800012f2 <uvmalloc+0x76>
    return oldsz;
    8000131a:	852e                	mv	a0,a1
}
    8000131c:	8082                	ret
  return newsz;
    8000131e:	8532                	mv	a0,a2
    80001320:	bfc9                	j	800012f2 <uvmalloc+0x76>

0000000080001322 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001322:	7179                	addi	sp,sp,-48
    80001324:	f406                	sd	ra,40(sp)
    80001326:	f022                	sd	s0,32(sp)
    80001328:	ec26                	sd	s1,24(sp)
    8000132a:	e84a                	sd	s2,16(sp)
    8000132c:	e44e                	sd	s3,8(sp)
    8000132e:	e052                	sd	s4,0(sp)
    80001330:	1800                	addi	s0,sp,48
    80001332:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    80001334:	84aa                	mv	s1,a0
    80001336:	6905                	lui	s2,0x1
    80001338:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    8000133a:	4985                	li	s3,1
    8000133c:	a819                	j	80001352 <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    8000133e:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001340:	00c79513          	slli	a0,a5,0xc
    80001344:	fdfff0ef          	jal	80001322 <freewalk>
      pagetable[i] = 0;
    80001348:	0004b023          	sd	zero,0(s1)
  for (int i = 0; i < 512; i++) {
    8000134c:	04a1                	addi	s1,s1,8
    8000134e:	01248f63          	beq	s1,s2,8000136c <freewalk+0x4a>
    pte_t pte = pagetable[i];
    80001352:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80001354:	00f7f713          	andi	a4,a5,15
    80001358:	ff3703e3          	beq	a4,s3,8000133e <freewalk+0x1c>
    } else if (pte & PTE_V) {
    8000135c:	8b85                	andi	a5,a5,1
    8000135e:	d7fd                	beqz	a5,8000134c <freewalk+0x2a>
      panic("freewalk: leaf");
    80001360:	00006517          	auipc	a0,0x6
    80001364:	dd850513          	addi	a0,a0,-552 # 80007138 <etext+0x138>
    80001368:	c88ff0ef          	jal	800007f0 <panic>
    }
  }
  kfree((void *)pagetable);
    8000136c:	8552                	mv	a0,s4
    8000136e:	ebaff0ef          	jal	80000a28 <kfree>
}
    80001372:	70a2                	ld	ra,40(sp)
    80001374:	7402                	ld	s0,32(sp)
    80001376:	64e2                	ld	s1,24(sp)
    80001378:	6942                	ld	s2,16(sp)
    8000137a:	69a2                	ld	s3,8(sp)
    8000137c:	6a02                	ld	s4,0(sp)
    8000137e:	6145                	addi	sp,sp,48
    80001380:	8082                	ret

0000000080001382 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001382:	1101                	addi	sp,sp,-32
    80001384:	ec06                	sd	ra,24(sp)
    80001386:	e822                	sd	s0,16(sp)
    80001388:	e426                	sd	s1,8(sp)
    8000138a:	1000                	addi	s0,sp,32
    8000138c:	84aa                	mv	s1,a0
  if (sz > 0)
    8000138e:	e989                	bnez	a1,800013a0 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001390:	8526                	mv	a0,s1
    80001392:	f91ff0ef          	jal	80001322 <freewalk>
}
    80001396:	60e2                	ld	ra,24(sp)
    80001398:	6442                	ld	s0,16(sp)
    8000139a:	64a2                	ld	s1,8(sp)
    8000139c:	6105                	addi	sp,sp,32
    8000139e:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    800013a0:	6785                	lui	a5,0x1
    800013a2:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013a4:	95be                	add	a1,a1,a5
    800013a6:	4685                	li	a3,1
    800013a8:	00c5d613          	srli	a2,a1,0xc
    800013ac:	4581                	li	a1,0
    800013ae:	e01ff0ef          	jal	800011ae <uvmunmap>
    800013b2:	bff9                	j	80001390 <uvmfree+0xe>

00000000800013b4 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    800013b4:	ce49                	beqz	a2,8000144e <uvmcopy+0x9a>
{
    800013b6:	715d                	addi	sp,sp,-80
    800013b8:	e486                	sd	ra,72(sp)
    800013ba:	e0a2                	sd	s0,64(sp)
    800013bc:	fc26                	sd	s1,56(sp)
    800013be:	f84a                	sd	s2,48(sp)
    800013c0:	f44e                	sd	s3,40(sp)
    800013c2:	f052                	sd	s4,32(sp)
    800013c4:	ec56                	sd	s5,24(sp)
    800013c6:	e85a                	sd	s6,16(sp)
    800013c8:	e45e                	sd	s7,8(sp)
    800013ca:	0880                	addi	s0,sp,80
    800013cc:	8aaa                	mv	s5,a0
    800013ce:	8b2e                	mv	s6,a1
    800013d0:	8a32                	mv	s4,a2
  for (i = 0; i < sz; i += PGSIZE) {
    800013d2:	4481                	li	s1,0
    800013d4:	a029                	j	800013de <uvmcopy+0x2a>
    800013d6:	6785                	lui	a5,0x1
    800013d8:	94be                	add	s1,s1,a5
    800013da:	0544fe63          	bgeu	s1,s4,80001436 <uvmcopy+0x82>
    if ((pte = walk(old, i, 0)) == 0)
    800013de:	4601                	li	a2,0
    800013e0:	85a6                	mv	a1,s1
    800013e2:	8556                	mv	a0,s5
    800013e4:	b27ff0ef          	jal	80000f0a <walk>
    800013e8:	d57d                	beqz	a0,800013d6 <uvmcopy+0x22>
      continue; // page table entry hasn't been allocated
    if ((*pte & PTE_V) == 0)
    800013ea:	6118                	ld	a4,0(a0)
    800013ec:	00177793          	andi	a5,a4,1
    800013f0:	d3fd                	beqz	a5,800013d6 <uvmcopy+0x22>
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    800013f2:	00a75593          	srli	a1,a4,0xa
    800013f6:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    800013fa:	3ff77913          	andi	s2,a4,1023
    if ((mem = kalloc()) == 0)
    800013fe:	f0cff0ef          	jal	80000b0a <kalloc>
    80001402:	89aa                	mv	s3,a0
    80001404:	c105                	beqz	a0,80001424 <uvmcopy+0x70>
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    80001406:	6605                	lui	a2,0x1
    80001408:	85de                	mv	a1,s7
    8000140a:	8e7ff0ef          	jal	80000cf0 <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    8000140e:	874a                	mv	a4,s2
    80001410:	86ce                	mv	a3,s3
    80001412:	6605                	lui	a2,0x1
    80001414:	85a6                	mv	a1,s1
    80001416:	855a                	mv	a0,s6
    80001418:	bcbff0ef          	jal	80000fe2 <mappages>
    8000141c:	dd4d                	beqz	a0,800013d6 <uvmcopy+0x22>
      kfree(mem);
    8000141e:	854e                	mv	a0,s3
    80001420:	e08ff0ef          	jal	80000a28 <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001424:	4685                	li	a3,1
    80001426:	00c4d613          	srli	a2,s1,0xc
    8000142a:	4581                	li	a1,0
    8000142c:	855a                	mv	a0,s6
    8000142e:	d81ff0ef          	jal	800011ae <uvmunmap>
  return -1;
    80001432:	557d                	li	a0,-1
    80001434:	a011                	j	80001438 <uvmcopy+0x84>
  return 0;
    80001436:	4501                	li	a0,0
}
    80001438:	60a6                	ld	ra,72(sp)
    8000143a:	6406                	ld	s0,64(sp)
    8000143c:	74e2                	ld	s1,56(sp)
    8000143e:	7942                	ld	s2,48(sp)
    80001440:	79a2                	ld	s3,40(sp)
    80001442:	7a02                	ld	s4,32(sp)
    80001444:	6ae2                	ld	s5,24(sp)
    80001446:	6b42                	ld	s6,16(sp)
    80001448:	6ba2                	ld	s7,8(sp)
    8000144a:	6161                	addi	sp,sp,80
    8000144c:	8082                	ret
  return 0;
    8000144e:	4501                	li	a0,0
}
    80001450:	8082                	ret

0000000080001452 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80001452:	1141                	addi	sp,sp,-16
    80001454:	e406                	sd	ra,8(sp)
    80001456:	e022                	sd	s0,0(sp)
    80001458:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    8000145a:	4601                	li	a2,0
    8000145c:	aafff0ef          	jal	80000f0a <walk>
  if (pte == 0)
    80001460:	c901                	beqz	a0,80001470 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001462:	611c                	ld	a5,0(a0)
    80001464:	9bbd                	andi	a5,a5,-17
    80001466:	e11c                	sd	a5,0(a0)
}
    80001468:	60a2                	ld	ra,8(sp)
    8000146a:	6402                	ld	s0,0(sp)
    8000146c:	0141                	addi	sp,sp,16
    8000146e:	8082                	ret
    panic("uvmclear");
    80001470:	00006517          	auipc	a0,0x6
    80001474:	cd850513          	addi	a0,a0,-808 # 80007148 <etext+0x148>
    80001478:	b78ff0ef          	jal	800007f0 <panic>

000000008000147c <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    8000147c:	1141                	addi	sp,sp,-16
    8000147e:	e406                	sd	ra,8(sp)
    80001480:	e022                	sd	s0,0(sp)
    80001482:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001484:	4601                	li	a2,0
    80001486:	a85ff0ef          	jal	80000f0a <walk>
  if (pte == 0) {
    8000148a:	c519                	beqz	a0,80001498 <ismapped+0x1c>
    return 0;
  }
  if (*pte & PTE_V) {
    8000148c:	6108                	ld	a0,0(a0)
    8000148e:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001490:	60a2                	ld	ra,8(sp)
    80001492:	6402                	ld	s0,0(sp)
    80001494:	0141                	addi	sp,sp,16
    80001496:	8082                	ret
    return 0;
    80001498:	4501                	li	a0,0
    8000149a:	bfdd                	j	80001490 <ismapped+0x14>

000000008000149c <vmfault>:
{
    8000149c:	7179                	addi	sp,sp,-48
    8000149e:	f406                	sd	ra,40(sp)
    800014a0:	f022                	sd	s0,32(sp)
    800014a2:	e44e                	sd	s3,8(sp)
    800014a4:	1800                	addi	s0,sp,48
    return 0;
    800014a6:	4981                	li	s3,0
  if (va >= psz)
    800014a8:	00b66863          	bltu	a2,a1,800014b8 <vmfault+0x1c>
}
    800014ac:	854e                	mv	a0,s3
    800014ae:	70a2                	ld	ra,40(sp)
    800014b0:	7402                	ld	s0,32(sp)
    800014b2:	69a2                	ld	s3,8(sp)
    800014b4:	6145                	addi	sp,sp,48
    800014b6:	8082                	ret
    800014b8:	ec26                	sd	s1,24(sp)
    800014ba:	e84a                	sd	s2,16(sp)
    800014bc:	892a                	mv	s2,a0
  va = PGROUNDDOWN(va);
    800014be:	77fd                	lui	a5,0xfffff
    800014c0:	00f674b3          	and	s1,a2,a5
  if (ismapped(pagetable, va)) {
    800014c4:	85a6                	mv	a1,s1
    800014c6:	fb7ff0ef          	jal	8000147c <ismapped>
    return 0;
    800014ca:	4981                	li	s3,0
  if (ismapped(pagetable, va)) {
    800014cc:	c501                	beqz	a0,800014d4 <vmfault+0x38>
    800014ce:	64e2                	ld	s1,24(sp)
    800014d0:	6942                	ld	s2,16(sp)
    800014d2:	bfe9                	j	800014ac <vmfault+0x10>
    800014d4:	e052                	sd	s4,0(sp)
  mem = (uint64)kalloc();
    800014d6:	e34ff0ef          	jal	80000b0a <kalloc>
    800014da:	8a2a                	mv	s4,a0
  if (mem == 0)
    800014dc:	c915                	beqz	a0,80001510 <vmfault+0x74>
  mem = (uint64)kalloc();
    800014de:	89aa                	mv	s3,a0
  memset((void *)mem, 0, PGSIZE);
    800014e0:	6605                	lui	a2,0x1
    800014e2:	4581                	li	a1,0
    800014e4:	fb0ff0ef          	jal	80000c94 <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    800014e8:	4759                	li	a4,22
    800014ea:	86d2                	mv	a3,s4
    800014ec:	6605                	lui	a2,0x1
    800014ee:	85a6                	mv	a1,s1
    800014f0:	854a                	mv	a0,s2
    800014f2:	af1ff0ef          	jal	80000fe2 <mappages>
    800014f6:	e509                	bnez	a0,80001500 <vmfault+0x64>
    800014f8:	64e2                	ld	s1,24(sp)
    800014fa:	6942                	ld	s2,16(sp)
    800014fc:	6a02                	ld	s4,0(sp)
    800014fe:	b77d                	j	800014ac <vmfault+0x10>
    kfree((void *)mem);
    80001500:	8552                	mv	a0,s4
    80001502:	d26ff0ef          	jal	80000a28 <kfree>
    return 0;
    80001506:	4981                	li	s3,0
    80001508:	64e2                	ld	s1,24(sp)
    8000150a:	6942                	ld	s2,16(sp)
    8000150c:	6a02                	ld	s4,0(sp)
    8000150e:	bf79                	j	800014ac <vmfault+0x10>
    80001510:	64e2                	ld	s1,24(sp)
    80001512:	6942                	ld	s2,16(sp)
    80001514:	6a02                	ld	s4,0(sp)
    80001516:	bf59                	j	800014ac <vmfault+0x10>

0000000080001518 <copyout>:
  while (len > 0) {
    80001518:	c745                	beqz	a4,800015c0 <copyout+0xa8>
{
    8000151a:	7159                	addi	sp,sp,-112
    8000151c:	f486                	sd	ra,104(sp)
    8000151e:	f0a2                	sd	s0,96(sp)
    80001520:	eca6                	sd	s1,88(sp)
    80001522:	e0d2                	sd	s4,64(sp)
    80001524:	f85a                	sd	s6,48(sp)
    80001526:	f45e                	sd	s7,40(sp)
    80001528:	f062                	sd	s8,32(sp)
    8000152a:	e46e                	sd	s11,8(sp)
    8000152c:	1880                	addi	s0,sp,112
    8000152e:	8c2a                	mv	s8,a0
    80001530:	8dae                	mv	s11,a1
    80001532:	8b32                	mv	s6,a2
    80001534:	8bb6                	mv	s7,a3
    80001536:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(dstva);
    80001538:	74fd                	lui	s1,0xfffff
    8000153a:	8cf1                	and	s1,s1,a2
    if (va0 >= MAXVA)
    8000153c:	57fd                	li	a5,-1
    8000153e:	83e9                	srli	a5,a5,0x1a
    80001540:	0897e263          	bltu	a5,s1,800015c4 <copyout+0xac>
    80001544:	e8ca                	sd	s2,80(sp)
    80001546:	e4ce                	sd	s3,72(sp)
    80001548:	fc56                	sd	s5,56(sp)
    8000154a:	ec66                	sd	s9,24(sp)
    8000154c:	e86a                	sd	s10,16(sp)
    8000154e:	6d05                	lui	s10,0x1
    80001550:	8cbe                	mv	s9,a5
    80001552:	a015                	j	80001576 <copyout+0x5e>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001554:	409b0533          	sub	a0,s6,s1
    80001558:	0009861b          	sext.w	a2,s3
    8000155c:	85de                	mv	a1,s7
    8000155e:	954a                	add	a0,a0,s2
    80001560:	f90ff0ef          	jal	80000cf0 <memmove>
    len -= n;
    80001564:	413a0a33          	sub	s4,s4,s3
    src += n;
    80001568:	9bce                	add	s7,s7,s3
  while (len > 0) {
    8000156a:	040a0463          	beqz	s4,800015b2 <copyout+0x9a>
    if (va0 >= MAXVA)
    8000156e:	055ced63          	bltu	s9,s5,800015c8 <copyout+0xb0>
    80001572:	84d6                	mv	s1,s5
    80001574:	8b56                	mv	s6,s5
    pa0 = walkaddr(pagetable, va0);
    80001576:	85a6                	mv	a1,s1
    80001578:	8562                	mv	a0,s8
    8000157a:	a2bff0ef          	jal	80000fa4 <walkaddr>
    8000157e:	892a                	mv	s2,a0
    if (pa0 == 0) {
    80001580:	e909                	bnez	a0,80001592 <copyout+0x7a>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    80001582:	4681                	li	a3,0
    80001584:	8626                	mv	a2,s1
    80001586:	85ee                	mv	a1,s11
    80001588:	8562                	mv	a0,s8
    8000158a:	f13ff0ef          	jal	8000149c <vmfault>
    8000158e:	892a                	mv	s2,a0
    80001590:	c139                	beqz	a0,800015d6 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    80001592:	4601                	li	a2,0
    80001594:	85a6                	mv	a1,s1
    80001596:	8562                	mv	a0,s8
    80001598:	973ff0ef          	jal	80000f0a <walk>
    if ((*pte & PTE_W) == 0)
    8000159c:	611c                	ld	a5,0(a0)
    8000159e:	8b91                	andi	a5,a5,4
    800015a0:	c3b1                	beqz	a5,800015e4 <copyout+0xcc>
    n = PGSIZE - (dstva - va0);
    800015a2:	01a48ab3          	add	s5,s1,s10
    800015a6:	416a89b3          	sub	s3,s5,s6
    if (n > len)
    800015aa:	fb3a75e3          	bgeu	s4,s3,80001554 <copyout+0x3c>
    800015ae:	89d2                	mv	s3,s4
    800015b0:	b755                	j	80001554 <copyout+0x3c>
  return 0;
    800015b2:	4501                	li	a0,0
    800015b4:	6946                	ld	s2,80(sp)
    800015b6:	69a6                	ld	s3,72(sp)
    800015b8:	7ae2                	ld	s5,56(sp)
    800015ba:	6ce2                	ld	s9,24(sp)
    800015bc:	6d42                	ld	s10,16(sp)
    800015be:	a80d                	j	800015f0 <copyout+0xd8>
    800015c0:	4501                	li	a0,0
}
    800015c2:	8082                	ret
      return -1;
    800015c4:	557d                	li	a0,-1
    800015c6:	a02d                	j	800015f0 <copyout+0xd8>
    800015c8:	557d                	li	a0,-1
    800015ca:	6946                	ld	s2,80(sp)
    800015cc:	69a6                	ld	s3,72(sp)
    800015ce:	7ae2                	ld	s5,56(sp)
    800015d0:	6ce2                	ld	s9,24(sp)
    800015d2:	6d42                	ld	s10,16(sp)
    800015d4:	a831                	j	800015f0 <copyout+0xd8>
        return -1;
    800015d6:	557d                	li	a0,-1
    800015d8:	6946                	ld	s2,80(sp)
    800015da:	69a6                	ld	s3,72(sp)
    800015dc:	7ae2                	ld	s5,56(sp)
    800015de:	6ce2                	ld	s9,24(sp)
    800015e0:	6d42                	ld	s10,16(sp)
    800015e2:	a039                	j	800015f0 <copyout+0xd8>
      return -1;
    800015e4:	557d                	li	a0,-1
    800015e6:	6946                	ld	s2,80(sp)
    800015e8:	69a6                	ld	s3,72(sp)
    800015ea:	7ae2                	ld	s5,56(sp)
    800015ec:	6ce2                	ld	s9,24(sp)
    800015ee:	6d42                	ld	s10,16(sp)
}
    800015f0:	70a6                	ld	ra,104(sp)
    800015f2:	7406                	ld	s0,96(sp)
    800015f4:	64e6                	ld	s1,88(sp)
    800015f6:	6a06                	ld	s4,64(sp)
    800015f8:	7b42                	ld	s6,48(sp)
    800015fa:	7ba2                	ld	s7,40(sp)
    800015fc:	7c02                	ld	s8,32(sp)
    800015fe:	6da2                	ld	s11,8(sp)
    80001600:	6165                	addi	sp,sp,112
    80001602:	8082                	ret

0000000080001604 <copyin>:
  while (len > 0) {
    80001604:	cb49                	beqz	a4,80001696 <copyin+0x92>
{
    80001606:	711d                	addi	sp,sp,-96
    80001608:	ec86                	sd	ra,88(sp)
    8000160a:	e8a2                	sd	s0,80(sp)
    8000160c:	e4a6                	sd	s1,72(sp)
    8000160e:	e0ca                	sd	s2,64(sp)
    80001610:	fc4e                	sd	s3,56(sp)
    80001612:	f852                	sd	s4,48(sp)
    80001614:	f456                	sd	s5,40(sp)
    80001616:	f05a                	sd	s6,32(sp)
    80001618:	ec5e                	sd	s7,24(sp)
    8000161a:	e862                	sd	s8,16(sp)
    8000161c:	e466                	sd	s9,8(sp)
    8000161e:	1080                	addi	s0,sp,96
    80001620:	8baa                	mv	s7,a0
    80001622:	8cae                	mv	s9,a1
    80001624:	8ab2                	mv	s5,a2
    80001626:	8936                	mv	s2,a3
    80001628:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    8000162a:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    8000162c:	6b05                	lui	s6,0x1
    8000162e:	a035                	j	8000165a <copyin+0x56>
    80001630:	412984b3          	sub	s1,s3,s2
    80001634:	94da                	add	s1,s1,s6
    if (n > len)
    80001636:	009a7363          	bgeu	s4,s1,8000163c <copyin+0x38>
    8000163a:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    8000163c:	413905b3          	sub	a1,s2,s3
    80001640:	0004861b          	sext.w	a2,s1
    80001644:	95aa                	add	a1,a1,a0
    80001646:	8556                	mv	a0,s5
    80001648:	ea8ff0ef          	jal	80000cf0 <memmove>
    len -= n;
    8000164c:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80001650:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80001652:	01698933          	add	s2,s3,s6
  while (len > 0) {
    80001656:	020a0263          	beqz	s4,8000167a <copyin+0x76>
    va0 = PGROUNDDOWN(srcva);
    8000165a:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    8000165e:	85ce                	mv	a1,s3
    80001660:	855e                	mv	a0,s7
    80001662:	943ff0ef          	jal	80000fa4 <walkaddr>
    if (pa0 == 0) {
    80001666:	f569                	bnez	a0,80001630 <copyin+0x2c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80001668:	4685                	li	a3,1
    8000166a:	864e                	mv	a2,s3
    8000166c:	85e6                	mv	a1,s9
    8000166e:	855e                	mv	a0,s7
    80001670:	e2dff0ef          	jal	8000149c <vmfault>
    80001674:	fd55                	bnez	a0,80001630 <copyin+0x2c>
        return -1;
    80001676:	557d                	li	a0,-1
    80001678:	a011                	j	8000167c <copyin+0x78>
  return 0;
    8000167a:	4501                	li	a0,0
}
    8000167c:	60e6                	ld	ra,88(sp)
    8000167e:	6446                	ld	s0,80(sp)
    80001680:	64a6                	ld	s1,72(sp)
    80001682:	6906                	ld	s2,64(sp)
    80001684:	79e2                	ld	s3,56(sp)
    80001686:	7a42                	ld	s4,48(sp)
    80001688:	7aa2                	ld	s5,40(sp)
    8000168a:	7b02                	ld	s6,32(sp)
    8000168c:	6be2                	ld	s7,24(sp)
    8000168e:	6c42                	ld	s8,16(sp)
    80001690:	6ca2                	ld	s9,8(sp)
    80001692:	6125                	addi	sp,sp,96
    80001694:	8082                	ret
  return 0;
    80001696:	4501                	li	a0,0
}
    80001698:	8082                	ret

000000008000169a <copyinstr>:
  while (got_null == 0 && max > 0) {
    8000169a:	c371                	beqz	a4,8000175e <copyinstr+0xc4>
{
    8000169c:	715d                	addi	sp,sp,-80
    8000169e:	e486                	sd	ra,72(sp)
    800016a0:	e0a2                	sd	s0,64(sp)
    800016a2:	fc26                	sd	s1,56(sp)
    800016a4:	f84a                	sd	s2,48(sp)
    800016a6:	f44e                	sd	s3,40(sp)
    800016a8:	f052                	sd	s4,32(sp)
    800016aa:	ec56                	sd	s5,24(sp)
    800016ac:	e85a                	sd	s6,16(sp)
    800016ae:	e45e                	sd	s7,8(sp)
    800016b0:	e062                	sd	s8,0(sp)
    800016b2:	0880                	addi	s0,sp,80
    800016b4:	8a2a                	mv	s4,a0
    800016b6:	8b2e                	mv	s6,a1
    800016b8:	8bb2                	mv	s7,a2
    800016ba:	8c36                	mv	s8,a3
    800016bc:	893a                	mv	s2,a4
    va0 = PGROUNDDOWN(srcva);
    800016be:	7afd                	lui	s5,0xfffff
    n = PGSIZE - (srcva - va0);
    800016c0:	6985                	lui	s3,0x1
    800016c2:	a0b1                	j	8000170e <copyinstr+0x74>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    800016c4:	4685                	li	a3,1
    800016c6:	8626                	mv	a2,s1
    800016c8:	85da                	mv	a1,s6
    800016ca:	8552                	mv	a0,s4
    800016cc:	dd1ff0ef          	jal	8000149c <vmfault>
    800016d0:	e531                	bnez	a0,8000171c <copyinstr+0x82>
        return -1;
    800016d2:	557d                	li	a0,-1
    800016d4:	a039                	j	800016e2 <copyinstr+0x48>
        *dst = '\0';
    800016d6:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffdb938>
    800016da:	4785                	li	a5,1
  if (got_null) {
    800016dc:	37fd                	addiw	a5,a5,-1
    800016de:	0007851b          	sext.w	a0,a5
}
    800016e2:	60a6                	ld	ra,72(sp)
    800016e4:	6406                	ld	s0,64(sp)
    800016e6:	74e2                	ld	s1,56(sp)
    800016e8:	7942                	ld	s2,48(sp)
    800016ea:	79a2                	ld	s3,40(sp)
    800016ec:	7a02                	ld	s4,32(sp)
    800016ee:	6ae2                	ld	s5,24(sp)
    800016f0:	6b42                	ld	s6,16(sp)
    800016f2:	6ba2                	ld	s7,8(sp)
    800016f4:	6c02                	ld	s8,0(sp)
    800016f6:	6161                	addi	sp,sp,80
    800016f8:	8082                	ret
    800016fa:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    800016fe:	972a                	add	a4,a4,a0
      --max;
    80001700:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    80001704:	01348c33          	add	s8,s1,s3
  while (got_null == 0 && max > 0) {
    80001708:	04e58563          	beq	a1,a4,80001752 <copyinstr+0xb8>
{
    8000170c:	8bbe                	mv	s7,a5
    va0 = PGROUNDDOWN(srcva);
    8000170e:	015c74b3          	and	s1,s8,s5
    pa0 = walkaddr(pagetable, va0);
    80001712:	85a6                	mv	a1,s1
    80001714:	8552                	mv	a0,s4
    80001716:	88fff0ef          	jal	80000fa4 <walkaddr>
    if (pa0 == 0) {
    8000171a:	d54d                	beqz	a0,800016c4 <copyinstr+0x2a>
    n = PGSIZE - (srcva - va0);
    8000171c:	41848633          	sub	a2,s1,s8
    80001720:	964e                	add	a2,a2,s3
    if (n > max)
    80001722:	00c97363          	bgeu	s2,a2,80001728 <copyinstr+0x8e>
    80001726:	864a                	mv	a2,s2
    char *p = (char *)(pa0 + (srcva - va0));
    80001728:	409c0c33          	sub	s8,s8,s1
    8000172c:	9c2a                	add	s8,s8,a0
    while (n > 0) {
    8000172e:	c605                	beqz	a2,80001756 <copyinstr+0xbc>
    80001730:	87de                	mv	a5,s7
    80001732:	855e                	mv	a0,s7
      if (*p == '\0') {
    80001734:	417c0733          	sub	a4,s8,s7
    while (n > 0) {
    80001738:	965e                	add	a2,a2,s7
    8000173a:	85be                	mv	a1,a5
      if (*p == '\0') {
    8000173c:	00f706b3          	add	a3,a4,a5
    80001740:	0006c683          	lbu	a3,0(a3) # fffffffffffff000 <end+0xffffffff7ffdb938>
    80001744:	dac9                	beqz	a3,800016d6 <copyinstr+0x3c>
        *dst = *p;
    80001746:	00d78023          	sb	a3,0(a5)
      dst++;
    8000174a:	0785                	addi	a5,a5,1
    while (n > 0) {
    8000174c:	fec797e3          	bne	a5,a2,8000173a <copyinstr+0xa0>
    80001750:	b76d                	j	800016fa <copyinstr+0x60>
    80001752:	4781                	li	a5,0
    80001754:	b761                	j	800016dc <copyinstr+0x42>
    srcva = va0 + PGSIZE;
    80001756:	6c05                	lui	s8,0x1
    80001758:	9c26                	add	s8,s8,s1
    8000175a:	87de                	mv	a5,s7
    8000175c:	bf45                	j	8000170c <copyinstr+0x72>
  int got_null = 0;
    8000175e:	4781                	li	a5,0
  if (got_null) {
    80001760:	37fd                	addiw	a5,a5,-1
    80001762:	0007851b          	sext.w	a0,a5
}
    80001766:	8082                	ret

0000000080001768 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001768:	7139                	addi	sp,sp,-64
    8000176a:	fc06                	sd	ra,56(sp)
    8000176c:	f822                	sd	s0,48(sp)
    8000176e:	f426                	sd	s1,40(sp)
    80001770:	f04a                	sd	s2,32(sp)
    80001772:	ec4e                	sd	s3,24(sp)
    80001774:	e852                	sd	s4,16(sp)
    80001776:	e456                	sd	s5,8(sp)
    80001778:	e05a                	sd	s6,0(sp)
    8000177a:	0080                	addi	s0,sp,64
    8000177c:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    8000177e:	00011497          	auipc	s1,0x11
    80001782:	16a48493          	addi	s1,s1,362 # 800128e8 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001786:	8b26                	mv	s6,s1
    80001788:	04fa5937          	lui	s2,0x4fa5
    8000178c:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    80001790:	0932                	slli	s2,s2,0xc
    80001792:	fa590913          	addi	s2,s2,-91
    80001796:	0932                	slli	s2,s2,0xc
    80001798:	fa590913          	addi	s2,s2,-91
    8000179c:	0932                	slli	s2,s2,0xc
    8000179e:	fa590913          	addi	s2,s2,-91
    800017a2:	040009b7          	lui	s3,0x4000
    800017a6:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800017a8:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    800017aa:	00017a97          	auipc	s5,0x17
    800017ae:	b3ea8a93          	addi	s5,s5,-1218 # 800182e8 <tickslock>
    char *pa = kalloc();
    800017b2:	b58ff0ef          	jal	80000b0a <kalloc>
    800017b6:	862a                	mv	a2,a0
    if (pa == 0)
    800017b8:	cd15                	beqz	a0,800017f4 <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int)(p - proc));
    800017ba:	416485b3          	sub	a1,s1,s6
    800017be:	858d                	srai	a1,a1,0x3
    800017c0:	032585b3          	mul	a1,a1,s2
    800017c4:	2585                	addiw	a1,a1,1
    800017c6:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800017ca:	4719                	li	a4,6
    800017cc:	6685                	lui	a3,0x1
    800017ce:	40b985b3          	sub	a1,s3,a1
    800017d2:	8552                	mv	a0,s4
    800017d4:	8bfff0ef          	jal	80001092 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    800017d8:	16848493          	addi	s1,s1,360
    800017dc:	fd549be3          	bne	s1,s5,800017b2 <proc_mapstacks+0x4a>
  }
}
    800017e0:	70e2                	ld	ra,56(sp)
    800017e2:	7442                	ld	s0,48(sp)
    800017e4:	74a2                	ld	s1,40(sp)
    800017e6:	7902                	ld	s2,32(sp)
    800017e8:	69e2                	ld	s3,24(sp)
    800017ea:	6a42                	ld	s4,16(sp)
    800017ec:	6aa2                	ld	s5,8(sp)
    800017ee:	6b02                	ld	s6,0(sp)
    800017f0:	6121                	addi	sp,sp,64
    800017f2:	8082                	ret
      panic("kalloc");
    800017f4:	00006517          	auipc	a0,0x6
    800017f8:	96450513          	addi	a0,a0,-1692 # 80007158 <etext+0x158>
    800017fc:	ff5fe0ef          	jal	800007f0 <panic>

0000000080001800 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001800:	7139                	addi	sp,sp,-64
    80001802:	fc06                	sd	ra,56(sp)
    80001804:	f822                	sd	s0,48(sp)
    80001806:	f426                	sd	s1,40(sp)
    80001808:	f04a                	sd	s2,32(sp)
    8000180a:	ec4e                	sd	s3,24(sp)
    8000180c:	e852                	sd	s4,16(sp)
    8000180e:	e456                	sd	s5,8(sp)
    80001810:	e05a                	sd	s6,0(sp)
    80001812:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    80001814:	00006597          	auipc	a1,0x6
    80001818:	94c58593          	addi	a1,a1,-1716 # 80007160 <etext+0x160>
    8000181c:	00011517          	auipc	a0,0x11
    80001820:	c9c50513          	addi	a0,a0,-868 # 800124b8 <pid_lock>
    80001824:	b36ff0ef          	jal	80000b5a <initlock>
  initlock(&wait_lock, "wait_lock");
    80001828:	00006597          	auipc	a1,0x6
    8000182c:	94058593          	addi	a1,a1,-1728 # 80007168 <etext+0x168>
    80001830:	00011517          	auipc	a0,0x11
    80001834:	ca050513          	addi	a0,a0,-864 # 800124d0 <wait_lock>
    80001838:	b22ff0ef          	jal	80000b5a <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000183c:	00011497          	auipc	s1,0x11
    80001840:	0ac48493          	addi	s1,s1,172 # 800128e8 <proc>
    initlock(&p->lock, "proc");
    80001844:	00006b17          	auipc	s6,0x6
    80001848:	934b0b13          	addi	s6,s6,-1740 # 80007178 <etext+0x178>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    8000184c:	8aa6                	mv	s5,s1
    8000184e:	04fa5937          	lui	s2,0x4fa5
    80001852:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    80001856:	0932                	slli	s2,s2,0xc
    80001858:	fa590913          	addi	s2,s2,-91
    8000185c:	0932                	slli	s2,s2,0xc
    8000185e:	fa590913          	addi	s2,s2,-91
    80001862:	0932                	slli	s2,s2,0xc
    80001864:	fa590913          	addi	s2,s2,-91
    80001868:	040009b7          	lui	s3,0x4000
    8000186c:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    8000186e:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80001870:	00017a17          	auipc	s4,0x17
    80001874:	a78a0a13          	addi	s4,s4,-1416 # 800182e8 <tickslock>
    initlock(&p->lock, "proc");
    80001878:	85da                	mv	a1,s6
    8000187a:	8526                	mv	a0,s1
    8000187c:	adeff0ef          	jal	80000b5a <initlock>
    p->state = UNUSED;
    80001880:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80001884:	415487b3          	sub	a5,s1,s5
    80001888:	878d                	srai	a5,a5,0x3
    8000188a:	032787b3          	mul	a5,a5,s2
    8000188e:	2785                	addiw	a5,a5,1
    80001890:	00d7979b          	slliw	a5,a5,0xd
    80001894:	40f987b3          	sub	a5,s3,a5
    80001898:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    8000189a:	16848493          	addi	s1,s1,360
    8000189e:	fd449de3          	bne	s1,s4,80001878 <procinit+0x78>
  }
}
    800018a2:	70e2                	ld	ra,56(sp)
    800018a4:	7442                	ld	s0,48(sp)
    800018a6:	74a2                	ld	s1,40(sp)
    800018a8:	7902                	ld	s2,32(sp)
    800018aa:	69e2                	ld	s3,24(sp)
    800018ac:	6a42                	ld	s4,16(sp)
    800018ae:	6aa2                	ld	s5,8(sp)
    800018b0:	6b02                	ld	s6,0(sp)
    800018b2:	6121                	addi	sp,sp,64
    800018b4:	8082                	ret

00000000800018b6 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    800018b6:	1141                	addi	sp,sp,-16
    800018b8:	e422                	sd	s0,8(sp)
    800018ba:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    800018bc:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    800018be:	2501                	sext.w	a0,a0
    800018c0:	6422                	ld	s0,8(sp)
    800018c2:	0141                	addi	sp,sp,16
    800018c4:	8082                	ret

00000000800018c6 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    800018c6:	1141                	addi	sp,sp,-16
    800018c8:	e422                	sd	s0,8(sp)
    800018ca:	0800                	addi	s0,sp,16
    800018cc:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    800018ce:	2781                	sext.w	a5,a5
    800018d0:	079e                	slli	a5,a5,0x7
  return c;
}
    800018d2:	00011517          	auipc	a0,0x11
    800018d6:	c1650513          	addi	a0,a0,-1002 # 800124e8 <cpus>
    800018da:	953e                	add	a0,a0,a5
    800018dc:	6422                	ld	s0,8(sp)
    800018de:	0141                	addi	sp,sp,16
    800018e0:	8082                	ret

00000000800018e2 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    800018e2:	1101                	addi	sp,sp,-32
    800018e4:	ec06                	sd	ra,24(sp)
    800018e6:	e822                	sd	s0,16(sp)
    800018e8:	e426                	sd	s1,8(sp)
    800018ea:	1000                	addi	s0,sp,32
  push_off();
    800018ec:	aaeff0ef          	jal	80000b9a <push_off>
    800018f0:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    800018f2:	2781                	sext.w	a5,a5
    800018f4:	079e                	slli	a5,a5,0x7
    800018f6:	00011717          	auipc	a4,0x11
    800018fa:	bc270713          	addi	a4,a4,-1086 # 800124b8 <pid_lock>
    800018fe:	97ba                	add	a5,a5,a4
    80001900:	7b84                	ld	s1,48(a5)
  pop_off();
    80001902:	b0eff0ef          	jal	80000c10 <pop_off>
  return p;
}
    80001906:	8526                	mv	a0,s1
    80001908:	60e2                	ld	ra,24(sp)
    8000190a:	6442                	ld	s0,16(sp)
    8000190c:	64a2                	ld	s1,8(sp)
    8000190e:	6105                	addi	sp,sp,32
    80001910:	8082                	ret

0000000080001912 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001912:	7179                	addi	sp,sp,-48
    80001914:	f406                	sd	ra,40(sp)
    80001916:	f022                	sd	s0,32(sp)
    80001918:	ec26                	sd	s1,24(sp)
    8000191a:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    8000191c:	fc7ff0ef          	jal	800018e2 <myproc>
    80001920:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001922:	b3aff0ef          	jal	80000c5c <release>

  if (first) {
    80001926:	00009797          	auipc	a5,0x9
    8000192a:	a3a7a783          	lw	a5,-1478(a5) # 8000a360 <first.1>
    8000192e:	cb9d                	beqz	a5,80001964 <forkret+0x52>
    first = 0;
    80001930:	00009797          	auipc	a5,0x9
    80001934:	a207a823          	sw	zero,-1488(a5) # 8000a360 <first.1>

    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001938:	4505                	li	a0,1
    8000193a:	497010ef          	jal	800035d0 <fsinit>

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    8000193e:	00006517          	auipc	a0,0x6
    80001942:	84250513          	addi	a0,a0,-1982 # 80007180 <etext+0x180>
    80001946:	fca43823          	sd	a0,-48(s0)
    8000194a:	fc043c23          	sd	zero,-40(s0)
    8000194e:	fd040593          	addi	a1,s0,-48
    80001952:	687020ef          	jal	800047d8 <kexec>
    80001956:	6cbc                	ld	a5,88(s1)
    80001958:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    8000195a:	6cbc                	ld	a5,88(s1)
    8000195c:	7bb8                	ld	a4,112(a5)
    8000195e:	57fd                	li	a5,-1
    80001960:	02f70d63          	beq	a4,a5,8000199a <forkret+0x88>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001964:	305000ef          	jal	80002468 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001968:	68a8                	ld	a0,80(s1)
    8000196a:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    8000196c:	04000737          	lui	a4,0x4000
    80001970:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001972:	0732                	slli	a4,a4,0xc
    80001974:	00004797          	auipc	a5,0x4
    80001978:	72878793          	addi	a5,a5,1832 # 8000609c <userret>
    8000197c:	00004697          	auipc	a3,0x4
    80001980:	68468693          	addi	a3,a3,1668 # 80006000 <_trampoline>
    80001984:	8f95                	sub	a5,a5,a3
    80001986:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001988:	577d                	li	a4,-1
    8000198a:	177e                	slli	a4,a4,0x3f
    8000198c:	8d59                	or	a0,a0,a4
    8000198e:	9782                	jalr	a5
}
    80001990:	70a2                	ld	ra,40(sp)
    80001992:	7402                	ld	s0,32(sp)
    80001994:	64e2                	ld	s1,24(sp)
    80001996:	6145                	addi	sp,sp,48
    80001998:	8082                	ret
      panic("exec");
    8000199a:	00005517          	auipc	a0,0x5
    8000199e:	7ee50513          	addi	a0,a0,2030 # 80007188 <etext+0x188>
    800019a2:	e4ffe0ef          	jal	800007f0 <panic>

00000000800019a6 <allocpid>:
{
    800019a6:	1101                	addi	sp,sp,-32
    800019a8:	ec06                	sd	ra,24(sp)
    800019aa:	e822                	sd	s0,16(sp)
    800019ac:	e426                	sd	s1,8(sp)
    800019ae:	e04a                	sd	s2,0(sp)
    800019b0:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    800019b2:	00011917          	auipc	s2,0x11
    800019b6:	b0690913          	addi	s2,s2,-1274 # 800124b8 <pid_lock>
    800019ba:	854a                	mv	a0,s2
    800019bc:	a14ff0ef          	jal	80000bd0 <acquire>
  pid = nextpid;
    800019c0:	00009797          	auipc	a5,0x9
    800019c4:	9a478793          	addi	a5,a5,-1628 # 8000a364 <nextpid>
    800019c8:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800019ca:	0014871b          	addiw	a4,s1,1
    800019ce:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800019d0:	854a                	mv	a0,s2
    800019d2:	a8aff0ef          	jal	80000c5c <release>
}
    800019d6:	8526                	mv	a0,s1
    800019d8:	60e2                	ld	ra,24(sp)
    800019da:	6442                	ld	s0,16(sp)
    800019dc:	64a2                	ld	s1,8(sp)
    800019de:	6902                	ld	s2,0(sp)
    800019e0:	6105                	addi	sp,sp,32
    800019e2:	8082                	ret

00000000800019e4 <proc_pagetable>:
{
    800019e4:	1101                	addi	sp,sp,-32
    800019e6:	ec06                	sd	ra,24(sp)
    800019e8:	e822                	sd	s0,16(sp)
    800019ea:	e426                	sd	s1,8(sp)
    800019ec:	e04a                	sd	s2,0(sp)
    800019ee:	1000                	addi	s0,sp,32
    800019f0:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    800019f2:	f96ff0ef          	jal	80001188 <uvmcreate>
    800019f6:	84aa                	mv	s1,a0
  if (pagetable == 0)
    800019f8:	cd05                	beqz	a0,80001a30 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    800019fa:	4729                	li	a4,10
    800019fc:	00004697          	auipc	a3,0x4
    80001a00:	60468693          	addi	a3,a3,1540 # 80006000 <_trampoline>
    80001a04:	6605                	lui	a2,0x1
    80001a06:	040005b7          	lui	a1,0x4000
    80001a0a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a0c:	05b2                	slli	a1,a1,0xc
    80001a0e:	dd4ff0ef          	jal	80000fe2 <mappages>
    80001a12:	02054663          	bltz	a0,80001a3e <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80001a16:	4719                	li	a4,6
    80001a18:	05893683          	ld	a3,88(s2)
    80001a1c:	6605                	lui	a2,0x1
    80001a1e:	020005b7          	lui	a1,0x2000
    80001a22:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a24:	05b6                	slli	a1,a1,0xd
    80001a26:	8526                	mv	a0,s1
    80001a28:	dbaff0ef          	jal	80000fe2 <mappages>
    80001a2c:	00054f63          	bltz	a0,80001a4a <proc_pagetable+0x66>
}
    80001a30:	8526                	mv	a0,s1
    80001a32:	60e2                	ld	ra,24(sp)
    80001a34:	6442                	ld	s0,16(sp)
    80001a36:	64a2                	ld	s1,8(sp)
    80001a38:	6902                	ld	s2,0(sp)
    80001a3a:	6105                	addi	sp,sp,32
    80001a3c:	8082                	ret
    uvmfree(pagetable, 0);
    80001a3e:	4581                	li	a1,0
    80001a40:	8526                	mv	a0,s1
    80001a42:	941ff0ef          	jal	80001382 <uvmfree>
    return 0;
    80001a46:	4481                	li	s1,0
    80001a48:	b7e5                	j	80001a30 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a4a:	4681                	li	a3,0
    80001a4c:	4605                	li	a2,1
    80001a4e:	040005b7          	lui	a1,0x4000
    80001a52:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a54:	05b2                	slli	a1,a1,0xc
    80001a56:	8526                	mv	a0,s1
    80001a58:	f56ff0ef          	jal	800011ae <uvmunmap>
    uvmfree(pagetable, 0);
    80001a5c:	4581                	li	a1,0
    80001a5e:	8526                	mv	a0,s1
    80001a60:	923ff0ef          	jal	80001382 <uvmfree>
    return 0;
    80001a64:	4481                	li	s1,0
    80001a66:	b7e9                	j	80001a30 <proc_pagetable+0x4c>

0000000080001a68 <proc_freepagetable>:
{
    80001a68:	1101                	addi	sp,sp,-32
    80001a6a:	ec06                	sd	ra,24(sp)
    80001a6c:	e822                	sd	s0,16(sp)
    80001a6e:	e426                	sd	s1,8(sp)
    80001a70:	e04a                	sd	s2,0(sp)
    80001a72:	1000                	addi	s0,sp,32
    80001a74:	84aa                	mv	s1,a0
    80001a76:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a78:	4681                	li	a3,0
    80001a7a:	4605                	li	a2,1
    80001a7c:	040005b7          	lui	a1,0x4000
    80001a80:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a82:	05b2                	slli	a1,a1,0xc
    80001a84:	f2aff0ef          	jal	800011ae <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001a88:	4681                	li	a3,0
    80001a8a:	4605                	li	a2,1
    80001a8c:	020005b7          	lui	a1,0x2000
    80001a90:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a92:	05b6                	slli	a1,a1,0xd
    80001a94:	8526                	mv	a0,s1
    80001a96:	f18ff0ef          	jal	800011ae <uvmunmap>
  uvmfree(pagetable, sz);
    80001a9a:	85ca                	mv	a1,s2
    80001a9c:	8526                	mv	a0,s1
    80001a9e:	8e5ff0ef          	jal	80001382 <uvmfree>
}
    80001aa2:	60e2                	ld	ra,24(sp)
    80001aa4:	6442                	ld	s0,16(sp)
    80001aa6:	64a2                	ld	s1,8(sp)
    80001aa8:	6902                	ld	s2,0(sp)
    80001aaa:	6105                	addi	sp,sp,32
    80001aac:	8082                	ret

0000000080001aae <freeproc>:
{
    80001aae:	1101                	addi	sp,sp,-32
    80001ab0:	ec06                	sd	ra,24(sp)
    80001ab2:	e822                	sd	s0,16(sp)
    80001ab4:	e426                	sd	s1,8(sp)
    80001ab6:	1000                	addi	s0,sp,32
    80001ab8:	84aa                	mv	s1,a0
  if (p->trapframe)
    80001aba:	6d28                	ld	a0,88(a0)
    80001abc:	c119                	beqz	a0,80001ac2 <freeproc+0x14>
    kfree((void *)p->trapframe);
    80001abe:	f6bfe0ef          	jal	80000a28 <kfree>
  p->trapframe = 0;
    80001ac2:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001ac6:	68a8                	ld	a0,80(s1)
    80001ac8:	c501                	beqz	a0,80001ad0 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001aca:	64ac                	ld	a1,72(s1)
    80001acc:	f9dff0ef          	jal	80001a68 <proc_freepagetable>
  p->pagetable = 0;
    80001ad0:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001ad4:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001ad8:	0204a823          	sw	zero,48(s1)
  p->name[0] = 0;
    80001adc:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001ae0:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001ae4:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001ae8:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001aec:	0004ac23          	sw	zero,24(s1)
}
    80001af0:	60e2                	ld	ra,24(sp)
    80001af2:	6442                	ld	s0,16(sp)
    80001af4:	64a2                	ld	s1,8(sp)
    80001af6:	6105                	addi	sp,sp,32
    80001af8:	8082                	ret

0000000080001afa <allocproc>:
{
    80001afa:	1101                	addi	sp,sp,-32
    80001afc:	ec06                	sd	ra,24(sp)
    80001afe:	e822                	sd	s0,16(sp)
    80001b00:	e426                	sd	s1,8(sp)
    80001b02:	e04a                	sd	s2,0(sp)
    80001b04:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b06:	00011497          	auipc	s1,0x11
    80001b0a:	de248493          	addi	s1,s1,-542 # 800128e8 <proc>
    80001b0e:	00016917          	auipc	s2,0x16
    80001b12:	7da90913          	addi	s2,s2,2010 # 800182e8 <tickslock>
    acquire(&p->lock);
    80001b16:	8526                	mv	a0,s1
    80001b18:	8b8ff0ef          	jal	80000bd0 <acquire>
    if (p->state == UNUSED) {
    80001b1c:	4c9c                	lw	a5,24(s1)
    80001b1e:	cb91                	beqz	a5,80001b32 <allocproc+0x38>
      release(&p->lock);
    80001b20:	8526                	mv	a0,s1
    80001b22:	93aff0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001b26:	16848493          	addi	s1,s1,360
    80001b2a:	ff2496e3          	bne	s1,s2,80001b16 <allocproc+0x1c>
  return 0;
    80001b2e:	4481                	li	s1,0
    80001b30:	a099                	j	80001b76 <allocproc+0x7c>
  p->pid = allocpid();
    80001b32:	e75ff0ef          	jal	800019a6 <allocpid>
    80001b36:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001b38:	4785                	li	a5,1
    80001b3a:	cc9c                	sw	a5,24(s1)
  p->tracemask = 0;
    80001b3c:	0204aa23          	sw	zero,52(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80001b40:	fcbfe0ef          	jal	80000b0a <kalloc>
    80001b44:	892a                	mv	s2,a0
    80001b46:	eca8                	sd	a0,88(s1)
    80001b48:	cd15                	beqz	a0,80001b84 <allocproc+0x8a>
  p->pagetable = proc_pagetable(p);
    80001b4a:	8526                	mv	a0,s1
    80001b4c:	e99ff0ef          	jal	800019e4 <proc_pagetable>
    80001b50:	892a                	mv	s2,a0
    80001b52:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001b54:	c121                	beqz	a0,80001b94 <allocproc+0x9a>
  memset(&p->context, 0, sizeof(p->context));
    80001b56:	07000613          	li	a2,112
    80001b5a:	4581                	li	a1,0
    80001b5c:	06048513          	addi	a0,s1,96
    80001b60:	934ff0ef          	jal	80000c94 <memset>
  p->context.ra = (uint64)forkret;
    80001b64:	00000797          	auipc	a5,0x0
    80001b68:	dae78793          	addi	a5,a5,-594 # 80001912 <forkret>
    80001b6c:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001b6e:	60bc                	ld	a5,64(s1)
    80001b70:	6705                	lui	a4,0x1
    80001b72:	97ba                	add	a5,a5,a4
    80001b74:	f4bc                	sd	a5,104(s1)
}
    80001b76:	8526                	mv	a0,s1
    80001b78:	60e2                	ld	ra,24(sp)
    80001b7a:	6442                	ld	s0,16(sp)
    80001b7c:	64a2                	ld	s1,8(sp)
    80001b7e:	6902                	ld	s2,0(sp)
    80001b80:	6105                	addi	sp,sp,32
    80001b82:	8082                	ret
    freeproc(p);
    80001b84:	8526                	mv	a0,s1
    80001b86:	f29ff0ef          	jal	80001aae <freeproc>
    release(&p->lock);
    80001b8a:	8526                	mv	a0,s1
    80001b8c:	8d0ff0ef          	jal	80000c5c <release>
    return 0;
    80001b90:	84ca                	mv	s1,s2
    80001b92:	b7d5                	j	80001b76 <allocproc+0x7c>
    freeproc(p);
    80001b94:	8526                	mv	a0,s1
    80001b96:	f19ff0ef          	jal	80001aae <freeproc>
    release(&p->lock);
    80001b9a:	8526                	mv	a0,s1
    80001b9c:	8c0ff0ef          	jal	80000c5c <release>
    return 0;
    80001ba0:	84ca                	mv	s1,s2
    80001ba2:	bfd1                	j	80001b76 <allocproc+0x7c>

0000000080001ba4 <userinit>:
{
    80001ba4:	1101                	addi	sp,sp,-32
    80001ba6:	ec06                	sd	ra,24(sp)
    80001ba8:	e822                	sd	s0,16(sp)
    80001baa:	e426                	sd	s1,8(sp)
    80001bac:	1000                	addi	s0,sp,32
  p = allocproc();
    80001bae:	f4dff0ef          	jal	80001afa <allocproc>
    80001bb2:	84aa                	mv	s1,a0
  initproc = p;
    80001bb4:	00008797          	auipc	a5,0x8
    80001bb8:	7ea7be23          	sd	a0,2044(a5) # 8000a3b0 <initproc>
  p->cwd = namei("/");
    80001bbc:	00005517          	auipc	a0,0x5
    80001bc0:	5d450513          	addi	a0,a0,1492 # 80007190 <etext+0x190>
    80001bc4:	747010ef          	jal	80003b0a <namei>
    80001bc8:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001bcc:	478d                	li	a5,3
    80001bce:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001bd0:	8526                	mv	a0,s1
    80001bd2:	88aff0ef          	jal	80000c5c <release>
}
    80001bd6:	60e2                	ld	ra,24(sp)
    80001bd8:	6442                	ld	s0,16(sp)
    80001bda:	64a2                	ld	s1,8(sp)
    80001bdc:	6105                	addi	sp,sp,32
    80001bde:	8082                	ret

0000000080001be0 <growproc>:
{
    80001be0:	1101                	addi	sp,sp,-32
    80001be2:	ec06                	sd	ra,24(sp)
    80001be4:	e822                	sd	s0,16(sp)
    80001be6:	e426                	sd	s1,8(sp)
    80001be8:	e04a                	sd	s2,0(sp)
    80001bea:	1000                	addi	s0,sp,32
    80001bec:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001bee:	cf5ff0ef          	jal	800018e2 <myproc>
    80001bf2:	892a                	mv	s2,a0
  sz = p->sz;
    80001bf4:	652c                	ld	a1,72(a0)
  if (n > 0) {
    80001bf6:	02905963          	blez	s1,80001c28 <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    80001bfa:	00b48633          	add	a2,s1,a1
    80001bfe:	020007b7          	lui	a5,0x2000
    80001c02:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001c04:	07b6                	slli	a5,a5,0xd
    80001c06:	02c7ea63          	bltu	a5,a2,80001c3a <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001c0a:	4691                	li	a3,4
    80001c0c:	6928                	ld	a0,80(a0)
    80001c0e:	e6eff0ef          	jal	8000127c <uvmalloc>
    80001c12:	85aa                	mv	a1,a0
    80001c14:	c50d                	beqz	a0,80001c3e <growproc+0x5e>
  p->sz = sz;
    80001c16:	04b93423          	sd	a1,72(s2)
  return 0;
    80001c1a:	4501                	li	a0,0
}
    80001c1c:	60e2                	ld	ra,24(sp)
    80001c1e:	6442                	ld	s0,16(sp)
    80001c20:	64a2                	ld	s1,8(sp)
    80001c22:	6902                	ld	s2,0(sp)
    80001c24:	6105                	addi	sp,sp,32
    80001c26:	8082                	ret
  } else if (n < 0) {
    80001c28:	fe04d7e3          	bgez	s1,80001c16 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001c2c:	00b48633          	add	a2,s1,a1
    80001c30:	6928                	ld	a0,80(a0)
    80001c32:	e06ff0ef          	jal	80001238 <uvmdealloc>
    80001c36:	85aa                	mv	a1,a0
    80001c38:	bff9                	j	80001c16 <growproc+0x36>
      return -1;
    80001c3a:	557d                	li	a0,-1
    80001c3c:	b7c5                	j	80001c1c <growproc+0x3c>
      return -1;
    80001c3e:	557d                	li	a0,-1
    80001c40:	bff1                	j	80001c1c <growproc+0x3c>

0000000080001c42 <kfork>:
{
    80001c42:	7139                	addi	sp,sp,-64
    80001c44:	fc06                	sd	ra,56(sp)
    80001c46:	f822                	sd	s0,48(sp)
    80001c48:	f04a                	sd	s2,32(sp)
    80001c4a:	e456                	sd	s5,8(sp)
    80001c4c:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001c4e:	c95ff0ef          	jal	800018e2 <myproc>
    80001c52:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001c54:	ea7ff0ef          	jal	80001afa <allocproc>
    80001c58:	0e050e63          	beqz	a0,80001d54 <kfork+0x112>
    80001c5c:	e852                	sd	s4,16(sp)
    80001c5e:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001c60:	048ab603          	ld	a2,72(s5)
    80001c64:	692c                	ld	a1,80(a0)
    80001c66:	050ab503          	ld	a0,80(s5)
    80001c6a:	f4aff0ef          	jal	800013b4 <uvmcopy>
    80001c6e:	04054a63          	bltz	a0,80001cc2 <kfork+0x80>
    80001c72:	f426                	sd	s1,40(sp)
    80001c74:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001c76:	048ab783          	ld	a5,72(s5)
    80001c7a:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001c7e:	058ab683          	ld	a3,88(s5)
    80001c82:	87b6                	mv	a5,a3
    80001c84:	058a3703          	ld	a4,88(s4)
    80001c88:	12068693          	addi	a3,a3,288
    80001c8c:	0007b803          	ld	a6,0(a5)
    80001c90:	6788                	ld	a0,8(a5)
    80001c92:	6b8c                	ld	a1,16(a5)
    80001c94:	6f90                	ld	a2,24(a5)
    80001c96:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001c9a:	e708                	sd	a0,8(a4)
    80001c9c:	eb0c                	sd	a1,16(a4)
    80001c9e:	ef10                	sd	a2,24(a4)
    80001ca0:	02078793          	addi	a5,a5,32
    80001ca4:	02070713          	addi	a4,a4,32
    80001ca8:	fed792e3          	bne	a5,a3,80001c8c <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001cac:	058a3783          	ld	a5,88(s4)
    80001cb0:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001cb4:	0d0a8493          	addi	s1,s5,208
    80001cb8:	0d0a0913          	addi	s2,s4,208
    80001cbc:	150a8993          	addi	s3,s5,336
    80001cc0:	a015                	j	80001ce4 <kfork+0xa2>
    freeproc(np);
    80001cc2:	8552                	mv	a0,s4
    80001cc4:	debff0ef          	jal	80001aae <freeproc>
    np->tracemask = p->tracemask;
    80001cc8:	034aa783          	lw	a5,52(s5)
    80001ccc:	02fa2a23          	sw	a5,52(s4)
    release(&np->lock);
    80001cd0:	8552                	mv	a0,s4
    80001cd2:	f8bfe0ef          	jal	80000c5c <release>
    return -1;
    80001cd6:	597d                	li	s2,-1
    80001cd8:	6a42                	ld	s4,16(sp)
    80001cda:	a0b5                	j	80001d46 <kfork+0x104>
  for (i = 0; i < NOFILE; i++)
    80001cdc:	04a1                	addi	s1,s1,8
    80001cde:	0921                	addi	s2,s2,8
    80001ce0:	01348963          	beq	s1,s3,80001cf2 <kfork+0xb0>
    if (p->ofile[i])
    80001ce4:	6088                	ld	a0,0(s1)
    80001ce6:	d97d                	beqz	a0,80001cdc <kfork+0x9a>
      np->ofile[i] = filedup(p->ofile[i]);
    80001ce8:	45c020ef          	jal	80004144 <filedup>
    80001cec:	00a93023          	sd	a0,0(s2)
    80001cf0:	b7f5                	j	80001cdc <kfork+0x9a>
  np->cwd = idup(p->cwd);
    80001cf2:	150ab503          	ld	a0,336(s5)
    80001cf6:	568010ef          	jal	8000325e <idup>
    80001cfa:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001cfe:	4641                	li	a2,16
    80001d00:	158a8593          	addi	a1,s5,344
    80001d04:	158a0513          	addi	a0,s4,344
    80001d08:	8caff0ef          	jal	80000dd2 <safestrcpy>
  pid = np->pid;
    80001d0c:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001d10:	8552                	mv	a0,s4
    80001d12:	f4bfe0ef          	jal	80000c5c <release>
  acquire(&wait_lock);
    80001d16:	00010497          	auipc	s1,0x10
    80001d1a:	7ba48493          	addi	s1,s1,1978 # 800124d0 <wait_lock>
    80001d1e:	8526                	mv	a0,s1
    80001d20:	eb1fe0ef          	jal	80000bd0 <acquire>
  np->parent = p;
    80001d24:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001d28:	8526                	mv	a0,s1
    80001d2a:	f33fe0ef          	jal	80000c5c <release>
  acquire(&np->lock);
    80001d2e:	8552                	mv	a0,s4
    80001d30:	ea1fe0ef          	jal	80000bd0 <acquire>
  np->state = RUNNABLE;
    80001d34:	478d                	li	a5,3
    80001d36:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001d3a:	8552                	mv	a0,s4
    80001d3c:	f21fe0ef          	jal	80000c5c <release>
  return pid;
    80001d40:	74a2                	ld	s1,40(sp)
    80001d42:	69e2                	ld	s3,24(sp)
    80001d44:	6a42                	ld	s4,16(sp)
}
    80001d46:	854a                	mv	a0,s2
    80001d48:	70e2                	ld	ra,56(sp)
    80001d4a:	7442                	ld	s0,48(sp)
    80001d4c:	7902                	ld	s2,32(sp)
    80001d4e:	6aa2                	ld	s5,8(sp)
    80001d50:	6121                	addi	sp,sp,64
    80001d52:	8082                	ret
    return -1;
    80001d54:	597d                	li	s2,-1
    80001d56:	bfc5                	j	80001d46 <kfork+0x104>

0000000080001d58 <scheduler>:
{
    80001d58:	711d                	addi	sp,sp,-96
    80001d5a:	ec86                	sd	ra,88(sp)
    80001d5c:	e8a2                	sd	s0,80(sp)
    80001d5e:	e4a6                	sd	s1,72(sp)
    80001d60:	e0ca                	sd	s2,64(sp)
    80001d62:	fc4e                	sd	s3,56(sp)
    80001d64:	f852                	sd	s4,48(sp)
    80001d66:	f456                	sd	s5,40(sp)
    80001d68:	f05a                	sd	s6,32(sp)
    80001d6a:	ec5e                	sd	s7,24(sp)
    80001d6c:	e862                	sd	s8,16(sp)
    80001d6e:	e466                	sd	s9,8(sp)
    80001d70:	1080                	addi	s0,sp,96
    80001d72:	8792                	mv	a5,tp
  int id = r_tp();
    80001d74:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001d76:	00779a93          	slli	s5,a5,0x7
    80001d7a:	00010717          	auipc	a4,0x10
    80001d7e:	73e70713          	addi	a4,a4,1854 # 800124b8 <pid_lock>
    80001d82:	9756                	add	a4,a4,s5
    80001d84:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001d88:	00010717          	auipc	a4,0x10
    80001d8c:	76870713          	addi	a4,a4,1896 # 800124f0 <cpus+0x8>
    80001d90:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001d92:	4c11                	li	s8,4
        c->proc = p;
    80001d94:	00010b17          	auipc	s6,0x10
    80001d98:	724b0b13          	addi	s6,s6,1828 # 800124b8 <pid_lock>
    80001d9c:	079e                	slli	a5,a5,0x7
    80001d9e:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001da2:	4b85                	li	s7,1
    for (p = proc; p < &proc[NPROC]; p++) {
    80001da4:	00016997          	auipc	s3,0x16
    80001da8:	54498993          	addi	s3,s3,1348 # 800182e8 <tickslock>
    80001dac:	a0a9                	j	80001df6 <scheduler+0x9e>
      release(&p->lock);
    80001dae:	8526                	mv	a0,s1
    80001db0:	eadfe0ef          	jal	80000c5c <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001db4:	16848493          	addi	s1,s1,360
    80001db8:	03348b63          	beq	s1,s3,80001dee <scheduler+0x96>
      acquire(&p->lock);
    80001dbc:	8526                	mv	a0,s1
    80001dbe:	e13fe0ef          	jal	80000bd0 <acquire>
      if (p->state == RUNNABLE) {
    80001dc2:	4c9c                	lw	a5,24(s1)
    80001dc4:	ff2795e3          	bne	a5,s2,80001dae <scheduler+0x56>
        p->state = RUNNING;
    80001dc8:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001dcc:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001dd0:	06048593          	addi	a1,s1,96
    80001dd4:	8556                	mv	a0,s5
    80001dd6:	5ec000ef          	jal	800023c2 <swtch>
    80001dda:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001ddc:	2781                	sext.w	a5,a5
    80001dde:	079e                	slli	a5,a5,0x7
    80001de0:	97da                	add	a5,a5,s6
    80001de2:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001de6:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001dea:	8cde                	mv	s9,s7
    80001dec:	b7c9                	j	80001dae <scheduler+0x56>
    if (found == 0) {
    80001dee:	000c9463          	bnez	s9,80001df6 <scheduler+0x9e>
      asm volatile("wfi");
    80001df2:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001df6:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001dfa:	10017073          	csrci	sstatus,2
    int found = 0;
    80001dfe:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    80001e00:	00011497          	auipc	s1,0x11
    80001e04:	ae848493          	addi	s1,s1,-1304 # 800128e8 <proc>
      if (p->state == RUNNABLE) {
    80001e08:	490d                	li	s2,3
    80001e0a:	bf4d                	j	80001dbc <scheduler+0x64>

0000000080001e0c <sched>:
{
    80001e0c:	7179                	addi	sp,sp,-48
    80001e0e:	f406                	sd	ra,40(sp)
    80001e10:	f022                	sd	s0,32(sp)
    80001e12:	ec26                	sd	s1,24(sp)
    80001e14:	e84a                	sd	s2,16(sp)
    80001e16:	e44e                	sd	s3,8(sp)
    80001e18:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e1a:	ac9ff0ef          	jal	800018e2 <myproc>
    80001e1e:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001e20:	d51fe0ef          	jal	80000b70 <holding>
    80001e24:	c92d                	beqz	a0,80001e96 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r"(x));
    80001e26:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80001e28:	2781                	sext.w	a5,a5
    80001e2a:	079e                	slli	a5,a5,0x7
    80001e2c:	00010717          	auipc	a4,0x10
    80001e30:	68c70713          	addi	a4,a4,1676 # 800124b8 <pid_lock>
    80001e34:	97ba                	add	a5,a5,a4
    80001e36:	0a87a703          	lw	a4,168(a5)
    80001e3a:	4785                	li	a5,1
    80001e3c:	06f71363          	bne	a4,a5,80001ea2 <sched+0x96>
  if (p->state == RUNNING)
    80001e40:	4c98                	lw	a4,24(s1)
    80001e42:	4791                	li	a5,4
    80001e44:	06f70563          	beq	a4,a5,80001eae <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001e48:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001e4c:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001e4e:	e7b5                	bnez	a5,80001eba <sched+0xae>
  asm volatile("mv %0, tp" : "=r"(x));
    80001e50:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001e52:	00010917          	auipc	s2,0x10
    80001e56:	66690913          	addi	s2,s2,1638 # 800124b8 <pid_lock>
    80001e5a:	2781                	sext.w	a5,a5
    80001e5c:	079e                	slli	a5,a5,0x7
    80001e5e:	97ca                	add	a5,a5,s2
    80001e60:	0ac7a983          	lw	s3,172(a5)
    80001e64:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001e66:	2781                	sext.w	a5,a5
    80001e68:	079e                	slli	a5,a5,0x7
    80001e6a:	00010597          	auipc	a1,0x10
    80001e6e:	68658593          	addi	a1,a1,1670 # 800124f0 <cpus+0x8>
    80001e72:	95be                	add	a1,a1,a5
    80001e74:	06048513          	addi	a0,s1,96
    80001e78:	54a000ef          	jal	800023c2 <swtch>
    80001e7c:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001e7e:	2781                	sext.w	a5,a5
    80001e80:	079e                	slli	a5,a5,0x7
    80001e82:	993e                	add	s2,s2,a5
    80001e84:	0b392623          	sw	s3,172(s2)
}
    80001e88:	70a2                	ld	ra,40(sp)
    80001e8a:	7402                	ld	s0,32(sp)
    80001e8c:	64e2                	ld	s1,24(sp)
    80001e8e:	6942                	ld	s2,16(sp)
    80001e90:	69a2                	ld	s3,8(sp)
    80001e92:	6145                	addi	sp,sp,48
    80001e94:	8082                	ret
    panic("sched p->lock");
    80001e96:	00005517          	auipc	a0,0x5
    80001e9a:	30250513          	addi	a0,a0,770 # 80007198 <etext+0x198>
    80001e9e:	953fe0ef          	jal	800007f0 <panic>
    panic("sched locks");
    80001ea2:	00005517          	auipc	a0,0x5
    80001ea6:	30650513          	addi	a0,a0,774 # 800071a8 <etext+0x1a8>
    80001eaa:	947fe0ef          	jal	800007f0 <panic>
    panic("sched RUNNING");
    80001eae:	00005517          	auipc	a0,0x5
    80001eb2:	30a50513          	addi	a0,a0,778 # 800071b8 <etext+0x1b8>
    80001eb6:	93bfe0ef          	jal	800007f0 <panic>
    panic("sched interruptible");
    80001eba:	00005517          	auipc	a0,0x5
    80001ebe:	30e50513          	addi	a0,a0,782 # 800071c8 <etext+0x1c8>
    80001ec2:	92ffe0ef          	jal	800007f0 <panic>

0000000080001ec6 <yield>:
{
    80001ec6:	1101                	addi	sp,sp,-32
    80001ec8:	ec06                	sd	ra,24(sp)
    80001eca:	e822                	sd	s0,16(sp)
    80001ecc:	e426                	sd	s1,8(sp)
    80001ece:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001ed0:	a13ff0ef          	jal	800018e2 <myproc>
    80001ed4:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001ed6:	cfbfe0ef          	jal	80000bd0 <acquire>
  p->state = RUNNABLE;
    80001eda:	478d                	li	a5,3
    80001edc:	cc9c                	sw	a5,24(s1)
  sched();
    80001ede:	f2fff0ef          	jal	80001e0c <sched>
  release(&p->lock);
    80001ee2:	8526                	mv	a0,s1
    80001ee4:	d79fe0ef          	jal	80000c5c <release>
}
    80001ee8:	60e2                	ld	ra,24(sp)
    80001eea:	6442                	ld	s0,16(sp)
    80001eec:	64a2                	ld	s1,8(sp)
    80001eee:	6105                	addi	sp,sp,32
    80001ef0:	8082                	ret

0000000080001ef2 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001ef2:	1101                	addi	sp,sp,-32
    80001ef4:	ec06                	sd	ra,24(sp)
    80001ef6:	e822                	sd	s0,16(sp)
    80001ef8:	e426                	sd	s1,8(sp)
    80001efa:	e04a                	sd	s2,0(sp)
    80001efc:	1000                	addi	s0,sp,32
    80001efe:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001f00:	9e3ff0ef          	jal	800018e2 <myproc>
    80001f04:	892a                	mv	s2,a0

  acquire(&p->lock);
    80001f06:	ccbfe0ef          	jal	80000bd0 <acquire>
  if (chan == 0)
    80001f0a:	cc81                	beqz	s1,80001f22 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    80001f0c:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    80001f10:	854a                	mv	a0,s2
    80001f12:	d4bfe0ef          	jal	80000c5c <release>
}
    80001f16:	60e2                	ld	ra,24(sp)
    80001f18:	6442                	ld	s0,16(sp)
    80001f1a:	64a2                	ld	s1,8(sp)
    80001f1c:	6902                	ld	s2,0(sp)
    80001f1e:	6105                	addi	sp,sp,32
    80001f20:	8082                	ret
    panic("sleep_prepare: zero chan");
    80001f22:	00005517          	auipc	a0,0x5
    80001f26:	2be50513          	addi	a0,a0,702 # 800071e0 <etext+0x1e0>
    80001f2a:	8c7fe0ef          	jal	800007f0 <panic>

0000000080001f2e <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80001f2e:	1101                	addi	sp,sp,-32
    80001f30:	ec06                	sd	ra,24(sp)
    80001f32:	e822                	sd	s0,16(sp)
    80001f34:	e426                	sd	s1,8(sp)
    80001f36:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f38:	9abff0ef          	jal	800018e2 <myproc>
    80001f3c:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80001f3e:	c93fe0ef          	jal	80000bd0 <acquire>
  if (p->chan != 0) {
    80001f42:	709c                	ld	a5,32(s1)
    80001f44:	c789                	beqz	a5,80001f4e <sleep+0x20>
    p->state = SLEEPING;
    80001f46:	4789                	li	a5,2
    80001f48:	cc9c                	sw	a5,24(s1)
    sched();
    80001f4a:	ec3ff0ef          	jal	80001e0c <sched>
  }
  release(&p->lock);
    80001f4e:	8526                	mv	a0,s1
    80001f50:	d0dfe0ef          	jal	80000c5c <release>
}
    80001f54:	60e2                	ld	ra,24(sp)
    80001f56:	6442                	ld	s0,16(sp)
    80001f58:	64a2                	ld	s1,8(sp)
    80001f5a:	6105                	addi	sp,sp,32
    80001f5c:	8082                	ret

0000000080001f5e <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80001f5e:	7139                	addi	sp,sp,-64
    80001f60:	fc06                	sd	ra,56(sp)
    80001f62:	f822                	sd	s0,48(sp)
    80001f64:	f426                	sd	s1,40(sp)
    80001f66:	f04a                	sd	s2,32(sp)
    80001f68:	ec4e                	sd	s3,24(sp)
    80001f6a:	e852                	sd	s4,16(sp)
    80001f6c:	e456                	sd	s5,8(sp)
    80001f6e:	0080                	addi	s0,sp,64
    80001f70:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001f72:	00011497          	auipc	s1,0x11
    80001f76:	97648493          	addi	s1,s1,-1674 # 800128e8 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80001f7a:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80001f7c:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80001f7e:	00016997          	auipc	s3,0x16
    80001f82:	36a98993          	addi	s3,s3,874 # 800182e8 <tickslock>
    80001f86:	a801                	j	80001f96 <wakeup+0x38>
      }
    }
    release(&p->lock);
    80001f88:	8526                	mv	a0,s1
    80001f8a:	cd3fe0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001f8e:	16848493          	addi	s1,s1,360
    80001f92:	03348063          	beq	s1,s3,80001fb2 <wakeup+0x54>
    acquire(&p->lock);
    80001f96:	8526                	mv	a0,s1
    80001f98:	c39fe0ef          	jal	80000bd0 <acquire>
    if (p->chan == chan) {
    80001f9c:	709c                	ld	a5,32(s1)
    80001f9e:	ff2795e3          	bne	a5,s2,80001f88 <wakeup+0x2a>
      p->chan = 0;
    80001fa2:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80001fa6:	4c9c                	lw	a5,24(s1)
    80001fa8:	ff4790e3          	bne	a5,s4,80001f88 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001fac:	0154ac23          	sw	s5,24(s1)
    80001fb0:	bfe1                	j	80001f88 <wakeup+0x2a>
  }
}
    80001fb2:	70e2                	ld	ra,56(sp)
    80001fb4:	7442                	ld	s0,48(sp)
    80001fb6:	74a2                	ld	s1,40(sp)
    80001fb8:	7902                	ld	s2,32(sp)
    80001fba:	69e2                	ld	s3,24(sp)
    80001fbc:	6a42                	ld	s4,16(sp)
    80001fbe:	6aa2                	ld	s5,8(sp)
    80001fc0:	6121                	addi	sp,sp,64
    80001fc2:	8082                	ret

0000000080001fc4 <reparent>:
{
    80001fc4:	7179                	addi	sp,sp,-48
    80001fc6:	f406                	sd	ra,40(sp)
    80001fc8:	f022                	sd	s0,32(sp)
    80001fca:	ec26                	sd	s1,24(sp)
    80001fcc:	e84a                	sd	s2,16(sp)
    80001fce:	e44e                	sd	s3,8(sp)
    80001fd0:	e052                	sd	s4,0(sp)
    80001fd2:	1800                	addi	s0,sp,48
    80001fd4:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001fd6:	00011497          	auipc	s1,0x11
    80001fda:	91248493          	addi	s1,s1,-1774 # 800128e8 <proc>
      pp->parent = initproc;
    80001fde:	00008a17          	auipc	s4,0x8
    80001fe2:	3d2a0a13          	addi	s4,s4,978 # 8000a3b0 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001fe6:	00016997          	auipc	s3,0x16
    80001fea:	30298993          	addi	s3,s3,770 # 800182e8 <tickslock>
    80001fee:	a029                	j	80001ff8 <reparent+0x34>
    80001ff0:	16848493          	addi	s1,s1,360
    80001ff4:	01348b63          	beq	s1,s3,8000200a <reparent+0x46>
    if (pp->parent == p) {
    80001ff8:	7c9c                	ld	a5,56(s1)
    80001ffa:	ff279be3          	bne	a5,s2,80001ff0 <reparent+0x2c>
      pp->parent = initproc;
    80001ffe:	000a3503          	ld	a0,0(s4)
    80002002:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002004:	f5bff0ef          	jal	80001f5e <wakeup>
    80002008:	b7e5                	j	80001ff0 <reparent+0x2c>
}
    8000200a:	70a2                	ld	ra,40(sp)
    8000200c:	7402                	ld	s0,32(sp)
    8000200e:	64e2                	ld	s1,24(sp)
    80002010:	6942                	ld	s2,16(sp)
    80002012:	69a2                	ld	s3,8(sp)
    80002014:	6a02                	ld	s4,0(sp)
    80002016:	6145                	addi	sp,sp,48
    80002018:	8082                	ret

000000008000201a <kexit>:
{
    8000201a:	7179                	addi	sp,sp,-48
    8000201c:	f406                	sd	ra,40(sp)
    8000201e:	f022                	sd	s0,32(sp)
    80002020:	ec26                	sd	s1,24(sp)
    80002022:	e84a                	sd	s2,16(sp)
    80002024:	e44e                	sd	s3,8(sp)
    80002026:	e052                	sd	s4,0(sp)
    80002028:	1800                	addi	s0,sp,48
    8000202a:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000202c:	8b7ff0ef          	jal	800018e2 <myproc>
    80002030:	89aa                	mv	s3,a0
  if (p == initproc)
    80002032:	00008797          	auipc	a5,0x8
    80002036:	37e7b783          	ld	a5,894(a5) # 8000a3b0 <initproc>
    8000203a:	0d050493          	addi	s1,a0,208
    8000203e:	15050913          	addi	s2,a0,336
    80002042:	00a79f63          	bne	a5,a0,80002060 <kexit+0x46>
    panic("init exiting");
    80002046:	00005517          	auipc	a0,0x5
    8000204a:	1ba50513          	addi	a0,a0,442 # 80007200 <etext+0x200>
    8000204e:	fa2fe0ef          	jal	800007f0 <panic>
      fileclose(f);
    80002052:	138020ef          	jal	8000418a <fileclose>
      p->ofile[fd] = 0;
    80002056:	0004b023          	sd	zero,0(s1)
  for (int fd = 0; fd < NOFILE; fd++) {
    8000205a:	04a1                	addi	s1,s1,8
    8000205c:	01248563          	beq	s1,s2,80002066 <kexit+0x4c>
    if (p->ofile[fd]) {
    80002060:	6088                	ld	a0,0(s1)
    80002062:	f965                	bnez	a0,80002052 <kexit+0x38>
    80002064:	bfdd                	j	8000205a <kexit+0x40>
  begin_op();
    80002066:	479010ef          	jal	80003cde <begin_op>
  iput(p->cwd);
    8000206a:	1509b503          	ld	a0,336(s3)
    8000206e:	3a8010ef          	jal	80003416 <iput>
  end_op();
    80002072:	4f3010ef          	jal	80003d64 <end_op>
  p->cwd = 0;
    80002076:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    8000207a:	00010497          	auipc	s1,0x10
    8000207e:	45648493          	addi	s1,s1,1110 # 800124d0 <wait_lock>
    80002082:	8526                	mv	a0,s1
    80002084:	b4dfe0ef          	jal	80000bd0 <acquire>
  reparent(p);
    80002088:	854e                	mv	a0,s3
    8000208a:	f3bff0ef          	jal	80001fc4 <reparent>
  wakeup(p->parent);
    8000208e:	0389b503          	ld	a0,56(s3)
    80002092:	ecdff0ef          	jal	80001f5e <wakeup>
  acquire(&p->lock);
    80002096:	854e                	mv	a0,s3
    80002098:	b39fe0ef          	jal	80000bd0 <acquire>
  p->xstate = status;
    8000209c:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800020a0:	4795                	li	a5,5
    800020a2:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800020a6:	8526                	mv	a0,s1
    800020a8:	bb5fe0ef          	jal	80000c5c <release>
  sched();
    800020ac:	d61ff0ef          	jal	80001e0c <sched>
  panic("zombie exit");
    800020b0:	00005517          	auipc	a0,0x5
    800020b4:	16050513          	addi	a0,a0,352 # 80007210 <etext+0x210>
    800020b8:	f38fe0ef          	jal	800007f0 <panic>

00000000800020bc <kkill>:
int
kkill(int pid)
{
  struct proc *p;

  if (pid == 0)
    800020bc:	c525                	beqz	a0,80002124 <kkill+0x68>
{
    800020be:	7179                	addi	sp,sp,-48
    800020c0:	f406                	sd	ra,40(sp)
    800020c2:	f022                	sd	s0,32(sp)
    800020c4:	ec26                	sd	s1,24(sp)
    800020c6:	e84a                	sd	s2,16(sp)
    800020c8:	e44e                	sd	s3,8(sp)
    800020ca:	1800                	addi	s0,sp,48
    800020cc:	892a                	mv	s2,a0
    return -1;

  for (p = proc; p < &proc[NPROC]; p++) {
    800020ce:	00011497          	auipc	s1,0x11
    800020d2:	81a48493          	addi	s1,s1,-2022 # 800128e8 <proc>
    800020d6:	00016997          	auipc	s3,0x16
    800020da:	21298993          	addi	s3,s3,530 # 800182e8 <tickslock>
    acquire(&p->lock);
    800020de:	8526                	mv	a0,s1
    800020e0:	af1fe0ef          	jal	80000bd0 <acquire>
    if (p->pid == pid) {
    800020e4:	589c                	lw	a5,48(s1)
    800020e6:	01278b63          	beq	a5,s2,800020fc <kkill+0x40>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800020ea:	8526                	mv	a0,s1
    800020ec:	b71fe0ef          	jal	80000c5c <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800020f0:	16848493          	addi	s1,s1,360
    800020f4:	ff3495e3          	bne	s1,s3,800020de <kkill+0x22>
  }
  return -1;
    800020f8:	557d                	li	a0,-1
    800020fa:	a819                	j	80002110 <kkill+0x54>
      p->killed = 1;
    800020fc:	4785                	li	a5,1
    800020fe:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING) {
    80002100:	4c98                	lw	a4,24(s1)
    80002102:	4789                	li	a5,2
    80002104:	00f70d63          	beq	a4,a5,8000211e <kkill+0x62>
      release(&p->lock);
    80002108:	8526                	mv	a0,s1
    8000210a:	b53fe0ef          	jal	80000c5c <release>
      return 0;
    8000210e:	4501                	li	a0,0
}
    80002110:	70a2                	ld	ra,40(sp)
    80002112:	7402                	ld	s0,32(sp)
    80002114:	64e2                	ld	s1,24(sp)
    80002116:	6942                	ld	s2,16(sp)
    80002118:	69a2                	ld	s3,8(sp)
    8000211a:	6145                	addi	sp,sp,48
    8000211c:	8082                	ret
        p->state = RUNNABLE;
    8000211e:	478d                	li	a5,3
    80002120:	cc9c                	sw	a5,24(s1)
    80002122:	b7dd                	j	80002108 <kkill+0x4c>
    return -1;
    80002124:	557d                	li	a0,-1
}
    80002126:	8082                	ret

0000000080002128 <setkilled>:

void
setkilled(struct proc *p)
{
    80002128:	1101                	addi	sp,sp,-32
    8000212a:	ec06                	sd	ra,24(sp)
    8000212c:	e822                	sd	s0,16(sp)
    8000212e:	e426                	sd	s1,8(sp)
    80002130:	1000                	addi	s0,sp,32
    80002132:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002134:	a9dfe0ef          	jal	80000bd0 <acquire>
  p->killed = 1;
    80002138:	4785                	li	a5,1
    8000213a:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    8000213c:	8526                	mv	a0,s1
    8000213e:	b1ffe0ef          	jal	80000c5c <release>
}
    80002142:	60e2                	ld	ra,24(sp)
    80002144:	6442                	ld	s0,16(sp)
    80002146:	64a2                	ld	s1,8(sp)
    80002148:	6105                	addi	sp,sp,32
    8000214a:	8082                	ret

000000008000214c <killed>:

int
killed(struct proc *p)
{
    8000214c:	1101                	addi	sp,sp,-32
    8000214e:	ec06                	sd	ra,24(sp)
    80002150:	e822                	sd	s0,16(sp)
    80002152:	e426                	sd	s1,8(sp)
    80002154:	e04a                	sd	s2,0(sp)
    80002156:	1000                	addi	s0,sp,32
    80002158:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    8000215a:	a77fe0ef          	jal	80000bd0 <acquire>
  k = p->killed;
    8000215e:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    80002162:	8526                	mv	a0,s1
    80002164:	af9fe0ef          	jal	80000c5c <release>
  return k;
}
    80002168:	854a                	mv	a0,s2
    8000216a:	60e2                	ld	ra,24(sp)
    8000216c:	6442                	ld	s0,16(sp)
    8000216e:	64a2                	ld	s1,8(sp)
    80002170:	6902                	ld	s2,0(sp)
    80002172:	6105                	addi	sp,sp,32
    80002174:	8082                	ret

0000000080002176 <kwait>:
{
    80002176:	715d                	addi	sp,sp,-80
    80002178:	e486                	sd	ra,72(sp)
    8000217a:	e0a2                	sd	s0,64(sp)
    8000217c:	fc26                	sd	s1,56(sp)
    8000217e:	f84a                	sd	s2,48(sp)
    80002180:	f44e                	sd	s3,40(sp)
    80002182:	f052                	sd	s4,32(sp)
    80002184:	ec56                	sd	s5,24(sp)
    80002186:	e85a                	sd	s6,16(sp)
    80002188:	e45e                	sd	s7,8(sp)
    8000218a:	e062                	sd	s8,0(sp)
    8000218c:	0880                	addi	s0,sp,80
    8000218e:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80002190:	f52ff0ef          	jal	800018e2 <myproc>
    80002194:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80002196:	00010517          	auipc	a0,0x10
    8000219a:	33a50513          	addi	a0,a0,826 # 800124d0 <wait_lock>
    8000219e:	a33fe0ef          	jal	80000bd0 <acquire>
    havekids = 0;
    800021a2:	4c01                	li	s8,0
        if (pp->state == ZOMBIE) {
    800021a4:	4a15                	li	s4,5
        havekids = 1;
    800021a6:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800021a8:	00016997          	auipc	s3,0x16
    800021ac:	14098993          	addi	s3,s3,320 # 800182e8 <tickslock>
    release(&wait_lock);
    800021b0:	00010b97          	auipc	s7,0x10
    800021b4:	320b8b93          	addi	s7,s7,800 # 800124d0 <wait_lock>
    800021b8:	a84d                	j	8000226a <kwait+0xf4>
          pid = pp->pid;
    800021ba:	0304a983          	lw	s3,48(s1)
          if (addr != 0 &&
    800021be:	000b0e63          	beqz	s6,800021da <kwait+0x64>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800021c2:	4711                	li	a4,4
    800021c4:	02c48693          	addi	a3,s1,44
    800021c8:	865a                	mv	a2,s6
    800021ca:	04893583          	ld	a1,72(s2)
    800021ce:	05093503          	ld	a0,80(s2)
    800021d2:	b46ff0ef          	jal	80001518 <copyout>
          if (addr != 0 &&
    800021d6:	02054d63          	bltz	a0,80002210 <kwait+0x9a>
          pp->parent = 0;
    800021da:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800021de:	8526                	mv	a0,s1
    800021e0:	8cfff0ef          	jal	80001aae <freeproc>
          release(&pp->lock);
    800021e4:	8526                	mv	a0,s1
    800021e6:	a77fe0ef          	jal	80000c5c <release>
          release(&wait_lock);
    800021ea:	00010517          	auipc	a0,0x10
    800021ee:	2e650513          	addi	a0,a0,742 # 800124d0 <wait_lock>
    800021f2:	a6bfe0ef          	jal	80000c5c <release>
}
    800021f6:	854e                	mv	a0,s3
    800021f8:	60a6                	ld	ra,72(sp)
    800021fa:	6406                	ld	s0,64(sp)
    800021fc:	74e2                	ld	s1,56(sp)
    800021fe:	7942                	ld	s2,48(sp)
    80002200:	79a2                	ld	s3,40(sp)
    80002202:	7a02                	ld	s4,32(sp)
    80002204:	6ae2                	ld	s5,24(sp)
    80002206:	6b42                	ld	s6,16(sp)
    80002208:	6ba2                	ld	s7,8(sp)
    8000220a:	6c02                	ld	s8,0(sp)
    8000220c:	6161                	addi	sp,sp,80
    8000220e:	8082                	ret
            release(&pp->lock);
    80002210:	8526                	mv	a0,s1
    80002212:	a4bfe0ef          	jal	80000c5c <release>
            release(&wait_lock);
    80002216:	00010517          	auipc	a0,0x10
    8000221a:	2ba50513          	addi	a0,a0,698 # 800124d0 <wait_lock>
    8000221e:	a3ffe0ef          	jal	80000c5c <release>
            return -1;
    80002222:	59fd                	li	s3,-1
    80002224:	bfc9                	j	800021f6 <kwait+0x80>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80002226:	16848493          	addi	s1,s1,360
    8000222a:	03348063          	beq	s1,s3,8000224a <kwait+0xd4>
      if (pp->parent == p) {
    8000222e:	7c9c                	ld	a5,56(s1)
    80002230:	ff279be3          	bne	a5,s2,80002226 <kwait+0xb0>
        acquire(&pp->lock);
    80002234:	8526                	mv	a0,s1
    80002236:	99bfe0ef          	jal	80000bd0 <acquire>
        if (pp->state == ZOMBIE) {
    8000223a:	4c9c                	lw	a5,24(s1)
    8000223c:	f7478fe3          	beq	a5,s4,800021ba <kwait+0x44>
        release(&pp->lock);
    80002240:	8526                	mv	a0,s1
    80002242:	a1bfe0ef          	jal	80000c5c <release>
        havekids = 1;
    80002246:	8756                	mv	a4,s5
    80002248:	bff9                	j	80002226 <kwait+0xb0>
    if (!havekids || killed(p)) {
    8000224a:	c715                	beqz	a4,80002276 <kwait+0x100>
    8000224c:	854a                	mv	a0,s2
    8000224e:	effff0ef          	jal	8000214c <killed>
    80002252:	e115                	bnez	a0,80002276 <kwait+0x100>
    sleep_prepare(p); //DOC: wait-sleep
    80002254:	854a                	mv	a0,s2
    80002256:	c9dff0ef          	jal	80001ef2 <sleep_prepare>
    release(&wait_lock);
    8000225a:	855e                	mv	a0,s7
    8000225c:	a01fe0ef          	jal	80000c5c <release>
    sleep();
    80002260:	ccfff0ef          	jal	80001f2e <sleep>
    acquire(&wait_lock);
    80002264:	855e                	mv	a0,s7
    80002266:	96bfe0ef          	jal	80000bd0 <acquire>
    havekids = 0;
    8000226a:	8762                	mv	a4,s8
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000226c:	00010497          	auipc	s1,0x10
    80002270:	67c48493          	addi	s1,s1,1660 # 800128e8 <proc>
    80002274:	bf6d                	j	8000222e <kwait+0xb8>
      release(&wait_lock);
    80002276:	00010517          	auipc	a0,0x10
    8000227a:	25a50513          	addi	a0,a0,602 # 800124d0 <wait_lock>
    8000227e:	9dffe0ef          	jal	80000c5c <release>
      return -1;
    80002282:	59fd                	li	s3,-1
    80002284:	bf8d                	j	800021f6 <kwait+0x80>

0000000080002286 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002286:	7179                	addi	sp,sp,-48
    80002288:	f406                	sd	ra,40(sp)
    8000228a:	f022                	sd	s0,32(sp)
    8000228c:	ec26                	sd	s1,24(sp)
    8000228e:	e84a                	sd	s2,16(sp)
    80002290:	e44e                	sd	s3,8(sp)
    80002292:	e052                	sd	s4,0(sp)
    80002294:	1800                	addi	s0,sp,48
    80002296:	84aa                	mv	s1,a0
    80002298:	892e                	mv	s2,a1
    8000229a:	89b2                	mv	s3,a2
    8000229c:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000229e:	e44ff0ef          	jal	800018e2 <myproc>
  if (user_dst) {
    800022a2:	c085                	beqz	s1,800022c2 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    800022a4:	8752                	mv	a4,s4
    800022a6:	86ce                	mv	a3,s3
    800022a8:	864a                	mv	a2,s2
    800022aa:	652c                	ld	a1,72(a0)
    800022ac:	6928                	ld	a0,80(a0)
    800022ae:	a6aff0ef          	jal	80001518 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800022b2:	70a2                	ld	ra,40(sp)
    800022b4:	7402                	ld	s0,32(sp)
    800022b6:	64e2                	ld	s1,24(sp)
    800022b8:	6942                	ld	s2,16(sp)
    800022ba:	69a2                	ld	s3,8(sp)
    800022bc:	6a02                	ld	s4,0(sp)
    800022be:	6145                	addi	sp,sp,48
    800022c0:	8082                	ret
    memmove((char *)dst, src, len);
    800022c2:	000a061b          	sext.w	a2,s4
    800022c6:	85ce                	mv	a1,s3
    800022c8:	854a                	mv	a0,s2
    800022ca:	a27fe0ef          	jal	80000cf0 <memmove>
    return 0;
    800022ce:	8526                	mv	a0,s1
    800022d0:	b7cd                	j	800022b2 <either_copyout+0x2c>

00000000800022d2 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800022d2:	7179                	addi	sp,sp,-48
    800022d4:	f406                	sd	ra,40(sp)
    800022d6:	f022                	sd	s0,32(sp)
    800022d8:	ec26                	sd	s1,24(sp)
    800022da:	e84a                	sd	s2,16(sp)
    800022dc:	e44e                	sd	s3,8(sp)
    800022de:	e052                	sd	s4,0(sp)
    800022e0:	1800                	addi	s0,sp,48
    800022e2:	892a                	mv	s2,a0
    800022e4:	84ae                	mv	s1,a1
    800022e6:	89b2                	mv	s3,a2
    800022e8:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800022ea:	df8ff0ef          	jal	800018e2 <myproc>
  if (user_src) {
    800022ee:	c085                	beqz	s1,8000230e <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800022f0:	8752                	mv	a4,s4
    800022f2:	86ce                	mv	a3,s3
    800022f4:	864a                	mv	a2,s2
    800022f6:	652c                	ld	a1,72(a0)
    800022f8:	6928                	ld	a0,80(a0)
    800022fa:	b0aff0ef          	jal	80001604 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800022fe:	70a2                	ld	ra,40(sp)
    80002300:	7402                	ld	s0,32(sp)
    80002302:	64e2                	ld	s1,24(sp)
    80002304:	6942                	ld	s2,16(sp)
    80002306:	69a2                	ld	s3,8(sp)
    80002308:	6a02                	ld	s4,0(sp)
    8000230a:	6145                	addi	sp,sp,48
    8000230c:	8082                	ret
    memmove(dst, (char *)src, len);
    8000230e:	000a061b          	sext.w	a2,s4
    80002312:	85ce                	mv	a1,s3
    80002314:	854a                	mv	a0,s2
    80002316:	9dbfe0ef          	jal	80000cf0 <memmove>
    return 0;
    8000231a:	8526                	mv	a0,s1
    8000231c:	b7cd                	j	800022fe <either_copyin+0x2c>

000000008000231e <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000231e:	715d                	addi	sp,sp,-80
    80002320:	e486                	sd	ra,72(sp)
    80002322:	e0a2                	sd	s0,64(sp)
    80002324:	fc26                	sd	s1,56(sp)
    80002326:	f84a                	sd	s2,48(sp)
    80002328:	f44e                	sd	s3,40(sp)
    8000232a:	f052                	sd	s4,32(sp)
    8000232c:	ec56                	sd	s5,24(sp)
    8000232e:	e85a                	sd	s6,16(sp)
    80002330:	e45e                	sd	s7,8(sp)
    80002332:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80002334:	00005517          	auipc	a0,0x5
    80002338:	d4450513          	addi	a0,a0,-700 # 80007078 <etext+0x78>
    8000233c:	9cefe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002340:	00010497          	auipc	s1,0x10
    80002344:	70048493          	addi	s1,s1,1792 # 80012a40 <proc+0x158>
    80002348:	00016917          	auipc	s2,0x16
    8000234c:	0f890913          	addi	s2,s2,248 # 80018440 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002350:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002352:	00005997          	auipc	s3,0x5
    80002356:	ece98993          	addi	s3,s3,-306 # 80007220 <etext+0x220>
    printk("%d %s %s", p->pid, state, p->name);
    8000235a:	00005a97          	auipc	s5,0x5
    8000235e:	ecea8a93          	addi	s5,s5,-306 # 80007228 <etext+0x228>
    printk("\n");
    80002362:	00005a17          	auipc	s4,0x5
    80002366:	d16a0a13          	addi	s4,s4,-746 # 80007078 <etext+0x78>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000236a:	00005b97          	auipc	s7,0x5
    8000236e:	496b8b93          	addi	s7,s7,1174 # 80007800 <states.0>
    80002372:	a829                	j	8000238c <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80002374:	ed86a583          	lw	a1,-296(a3)
    80002378:	8556                	mv	a0,s5
    8000237a:	990fe0ef          	jal	8000050a <printk>
    printk("\n");
    8000237e:	8552                	mv	a0,s4
    80002380:	98afe0ef          	jal	8000050a <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80002384:	16848493          	addi	s1,s1,360
    80002388:	03248263          	beq	s1,s2,800023ac <procdump+0x8e>
    if (p->state == UNUSED)
    8000238c:	86a6                	mv	a3,s1
    8000238e:	ec04a783          	lw	a5,-320(s1)
    80002392:	dbed                	beqz	a5,80002384 <procdump+0x66>
      state = "???";
    80002394:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002396:	fcfb6fe3          	bltu	s6,a5,80002374 <procdump+0x56>
    8000239a:	02079713          	slli	a4,a5,0x20
    8000239e:	01d75793          	srli	a5,a4,0x1d
    800023a2:	97de                	add	a5,a5,s7
    800023a4:	6390                	ld	a2,0(a5)
    800023a6:	f679                	bnez	a2,80002374 <procdump+0x56>
      state = "???";
    800023a8:	864e                	mv	a2,s3
    800023aa:	b7e9                	j	80002374 <procdump+0x56>
  }
}
    800023ac:	60a6                	ld	ra,72(sp)
    800023ae:	6406                	ld	s0,64(sp)
    800023b0:	74e2                	ld	s1,56(sp)
    800023b2:	7942                	ld	s2,48(sp)
    800023b4:	79a2                	ld	s3,40(sp)
    800023b6:	7a02                	ld	s4,32(sp)
    800023b8:	6ae2                	ld	s5,24(sp)
    800023ba:	6b42                	ld	s6,16(sp)
    800023bc:	6ba2                	ld	s7,8(sp)
    800023be:	6161                	addi	sp,sp,80
    800023c0:	8082                	ret

00000000800023c2 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800023c2:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800023c6:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800023ca:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800023cc:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800023ce:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800023d2:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800023d6:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800023da:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800023de:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800023e2:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800023e6:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800023ea:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800023ee:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800023f2:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800023f6:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800023fa:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800023fe:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80002400:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002402:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002406:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    8000240a:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    8000240e:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002412:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002416:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    8000241a:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    8000241e:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002422:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002426:	0685bd83          	ld	s11,104(a1)
        
        ret
    8000242a:	8082                	ret

000000008000242c <trapinit>:

extern int devintr();

void
trapinit(void)
{
    8000242c:	1141                	addi	sp,sp,-16
    8000242e:	e406                	sd	ra,8(sp)
    80002430:	e022                	sd	s0,0(sp)
    80002432:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002434:	00005597          	auipc	a1,0x5
    80002438:	e3458593          	addi	a1,a1,-460 # 80007268 <etext+0x268>
    8000243c:	00016517          	auipc	a0,0x16
    80002440:	eac50513          	addi	a0,a0,-340 # 800182e8 <tickslock>
    80002444:	f16fe0ef          	jal	80000b5a <initlock>
}
    80002448:	60a2                	ld	ra,8(sp)
    8000244a:	6402                	ld	s0,0(sp)
    8000244c:	0141                	addi	sp,sp,16
    8000244e:	8082                	ret

0000000080002450 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002450:	1141                	addi	sp,sp,-16
    80002452:	e422                	sd	s0,8(sp)
    80002454:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002456:	00003797          	auipc	a5,0x3
    8000245a:	17a78793          	addi	a5,a5,378 # 800055d0 <kernelvec>
    8000245e:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002462:	6422                	ld	s0,8(sp)
    80002464:	0141                	addi	sp,sp,16
    80002466:	8082                	ret

0000000080002468 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002468:	1141                	addi	sp,sp,-16
    8000246a:	e406                	sd	ra,8(sp)
    8000246c:	e022                	sd	s0,0(sp)
    8000246e:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002470:	c72ff0ef          	jal	800018e2 <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80002474:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002478:	04000737          	lui	a4,0x4000
    8000247c:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000247e:	0732                	slli	a4,a4,0xc
    80002480:	00004797          	auipc	a5,0x4
    80002484:	b8078793          	addi	a5,a5,-1152 # 80006000 <_trampoline>
    80002488:	00004697          	auipc	a3,0x4
    8000248c:	b7868693          	addi	a3,a3,-1160 # 80006000 <_trampoline>
    80002490:	8f95                	sub	a5,a5,a3
    80002492:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80002494:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002498:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    8000249a:	18002773          	csrr	a4,satp
    8000249e:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800024a0:	6d38                	ld	a4,88(a0)
    800024a2:	613c                	ld	a5,64(a0)
    800024a4:	6685                	lui	a3,0x1
    800024a6:	97b6                	add	a5,a5,a3
    800024a8:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800024aa:	6d3c                	ld	a5,88(a0)
    800024ac:	00000717          	auipc	a4,0x0
    800024b0:	0f870713          	addi	a4,a4,248 # 800025a4 <usertrap>
    800024b4:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    800024b6:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    800024b8:	8712                	mv	a4,tp
    800024ba:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800024bc:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800024c0:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800024c4:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800024c8:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800024cc:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    800024ce:	6f9c                	ld	a5,24(a5)
    800024d0:	14179073          	csrw	sepc,a5
}
    800024d4:	60a2                	ld	ra,8(sp)
    800024d6:	6402                	ld	s0,0(sp)
    800024d8:	0141                	addi	sp,sp,16
    800024da:	8082                	ret

00000000800024dc <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800024dc:	1101                	addi	sp,sp,-32
    800024de:	ec06                	sd	ra,24(sp)
    800024e0:	e822                	sd	s0,16(sp)
    800024e2:	1000                	addi	s0,sp,32
  if (cpuid() == 0) {
    800024e4:	bd2ff0ef          	jal	800018b6 <cpuid>
    800024e8:	cd11                	beqz	a0,80002504 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800024ea:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800024ee:	000f4737          	lui	a4,0xf4
    800024f2:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800024f6:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800024f8:	14d79073          	csrw	stimecmp,a5
}
    800024fc:	60e2                	ld	ra,24(sp)
    800024fe:	6442                	ld	s0,16(sp)
    80002500:	6105                	addi	sp,sp,32
    80002502:	8082                	ret
    80002504:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80002506:	00016497          	auipc	s1,0x16
    8000250a:	de248493          	addi	s1,s1,-542 # 800182e8 <tickslock>
    8000250e:	8526                	mv	a0,s1
    80002510:	ec0fe0ef          	jal	80000bd0 <acquire>
    ticks++;
    80002514:	00008517          	auipc	a0,0x8
    80002518:	ea450513          	addi	a0,a0,-348 # 8000a3b8 <ticks>
    8000251c:	411c                	lw	a5,0(a0)
    8000251e:	2785                	addiw	a5,a5,1
    80002520:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80002522:	a3dff0ef          	jal	80001f5e <wakeup>
    release(&tickslock);
    80002526:	8526                	mv	a0,s1
    80002528:	f34fe0ef          	jal	80000c5c <release>
    8000252c:	64a2                	ld	s1,8(sp)
    8000252e:	bf75                	j	800024ea <clockintr+0xe>

0000000080002530 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002530:	1101                	addi	sp,sp,-32
    80002532:	ec06                	sd	ra,24(sp)
    80002534:	e822                	sd	s0,16(sp)
    80002536:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80002538:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    8000253c:	57fd                	li	a5,-1
    8000253e:	17fe                	slli	a5,a5,0x3f
    80002540:	07a5                	addi	a5,a5,9
    80002542:	00f70c63          	beq	a4,a5,8000255a <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80002546:	57fd                	li	a5,-1
    80002548:	17fe                	slli	a5,a5,0x3f
    8000254a:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000254c:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    8000254e:	04f70763          	beq	a4,a5,8000259c <devintr+0x6c>
  }
}
    80002552:	60e2                	ld	ra,24(sp)
    80002554:	6442                	ld	s0,16(sp)
    80002556:	6105                	addi	sp,sp,32
    80002558:	8082                	ret
    8000255a:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000255c:	122030ef          	jal	8000567e <plic_claim>
    80002560:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80002562:	47a9                	li	a5,10
    80002564:	00f50963          	beq	a0,a5,80002576 <devintr+0x46>
    } else if (irq == VIRTIO0_IRQ) {
    80002568:	4785                	li	a5,1
    8000256a:	00f50963          	beq	a0,a5,8000257c <devintr+0x4c>
    return 1;
    8000256e:	4505                	li	a0,1
    } else if (irq) {
    80002570:	e889                	bnez	s1,80002582 <devintr+0x52>
    80002572:	64a2                	ld	s1,8(sp)
    80002574:	bff9                	j	80002552 <devintr+0x22>
      uartintr();
    80002576:	c36fe0ef          	jal	800009ac <uartintr>
    if (irq)
    8000257a:	a819                	j	80002590 <devintr+0x60>
      virtio_disk_intr();
    8000257c:	5ec030ef          	jal	80005b68 <virtio_disk_intr>
    if (irq)
    80002580:	a801                	j	80002590 <devintr+0x60>
      printk("unexpected interrupt irq=%d\n", irq);
    80002582:	85a6                	mv	a1,s1
    80002584:	00005517          	auipc	a0,0x5
    80002588:	cec50513          	addi	a0,a0,-788 # 80007270 <etext+0x270>
    8000258c:	f7ffd0ef          	jal	8000050a <printk>
      plic_complete(irq);
    80002590:	8526                	mv	a0,s1
    80002592:	10e030ef          	jal	800056a0 <plic_complete>
    return 1;
    80002596:	4505                	li	a0,1
    80002598:	64a2                	ld	s1,8(sp)
    8000259a:	bf65                	j	80002552 <devintr+0x22>
    clockintr();
    8000259c:	f41ff0ef          	jal	800024dc <clockintr>
    return 2;
    800025a0:	4509                	li	a0,2
    800025a2:	bf45                	j	80002552 <devintr+0x22>

00000000800025a4 <usertrap>:
{
    800025a4:	1101                	addi	sp,sp,-32
    800025a6:	ec06                	sd	ra,24(sp)
    800025a8:	e822                	sd	s0,16(sp)
    800025aa:	e426                	sd	s1,8(sp)
    800025ac:	e04a                	sd	s2,0(sp)
    800025ae:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800025b0:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    800025b4:	1007f793          	andi	a5,a5,256
    800025b8:	eba5                	bnez	a5,80002628 <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    800025ba:	00003797          	auipc	a5,0x3
    800025be:	01678793          	addi	a5,a5,22 # 800055d0 <kernelvec>
    800025c2:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800025c6:	b1cff0ef          	jal	800018e2 <myproc>
    800025ca:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800025cc:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    800025ce:	14102773          	csrr	a4,sepc
    800025d2:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    800025d4:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    800025d8:	47a1                	li	a5,8
    800025da:	04f70d63          	beq	a4,a5,80002634 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    800025de:	f53ff0ef          	jal	80002530 <devintr>
    800025e2:	892a                	mv	s2,a0
    800025e4:	e54d                	bnez	a0,8000268e <usertrap+0xea>
    800025e6:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    800025ea:	47bd                	li	a5,15
    800025ec:	08f70463          	beq	a4,a5,80002674 <usertrap+0xd0>
    800025f0:	14202773          	csrr	a4,scause
    800025f4:	47b5                	li	a5,13
    800025f6:	06f70f63          	beq	a4,a5,80002674 <usertrap+0xd0>
    800025fa:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800025fe:	5890                	lw	a2,48(s1)
    80002600:	00005517          	auipc	a0,0x5
    80002604:	cb050513          	addi	a0,a0,-848 # 800072b0 <etext+0x2b0>
    80002608:	f03fd0ef          	jal	8000050a <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000260c:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002610:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002614:	00005517          	auipc	a0,0x5
    80002618:	ccc50513          	addi	a0,a0,-820 # 800072e0 <etext+0x2e0>
    8000261c:	eeffd0ef          	jal	8000050a <printk>
    setkilled(p);
    80002620:	8526                	mv	a0,s1
    80002622:	b07ff0ef          	jal	80002128 <setkilled>
    80002626:	a015                	j	8000264a <usertrap+0xa6>
    panic("usertrap: not from user mode");
    80002628:	00005517          	auipc	a0,0x5
    8000262c:	c6850513          	addi	a0,a0,-920 # 80007290 <etext+0x290>
    80002630:	9c0fe0ef          	jal	800007f0 <panic>
    if (killed(p))
    80002634:	b19ff0ef          	jal	8000214c <killed>
    80002638:	e915                	bnez	a0,8000266c <usertrap+0xc8>
    p->trapframe->epc += 4;
    8000263a:	6cb8                	ld	a4,88(s1)
    8000263c:	6f1c                	ld	a5,24(a4)
    8000263e:	0791                	addi	a5,a5,4
    80002640:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80002642:	10016073          	csrsi	sstatus,2
    syscall();
    80002646:	24a000ef          	jal	80002890 <syscall>
  if (killed(p))
    8000264a:	8526                	mv	a0,s1
    8000264c:	b01ff0ef          	jal	8000214c <killed>
    80002650:	e521                	bnez	a0,80002698 <usertrap+0xf4>
  prepare_return();
    80002652:	e17ff0ef          	jal	80002468 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002656:	68a8                	ld	a0,80(s1)
    80002658:	8131                	srli	a0,a0,0xc
    8000265a:	57fd                	li	a5,-1
    8000265c:	17fe                	slli	a5,a5,0x3f
    8000265e:	8d5d                	or	a0,a0,a5
}
    80002660:	60e2                	ld	ra,24(sp)
    80002662:	6442                	ld	s0,16(sp)
    80002664:	64a2                	ld	s1,8(sp)
    80002666:	6902                	ld	s2,0(sp)
    80002668:	6105                	addi	sp,sp,32
    8000266a:	8082                	ret
      kexit(-1);
    8000266c:	557d                	li	a0,-1
    8000266e:	9adff0ef          	jal	8000201a <kexit>
    80002672:	b7e1                	j	8000263a <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80002674:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80002678:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    8000267c:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    8000267e:	0016b693          	seqz	a3,a3
    80002682:	64ac                	ld	a1,72(s1)
    80002684:	68a8                	ld	a0,80(s1)
    80002686:	e17fe0ef          	jal	8000149c <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    8000268a:	f161                	bnez	a0,8000264a <usertrap+0xa6>
    8000268c:	b7bd                	j	800025fa <usertrap+0x56>
  if (killed(p))
    8000268e:	8526                	mv	a0,s1
    80002690:	abdff0ef          	jal	8000214c <killed>
    80002694:	c511                	beqz	a0,800026a0 <usertrap+0xfc>
    80002696:	a011                	j	8000269a <usertrap+0xf6>
    80002698:	4901                	li	s2,0
    kexit(-1);
    8000269a:	557d                	li	a0,-1
    8000269c:	97fff0ef          	jal	8000201a <kexit>
  if (which_dev == 2)
    800026a0:	4789                	li	a5,2
    800026a2:	faf918e3          	bne	s2,a5,80002652 <usertrap+0xae>
    yield();
    800026a6:	821ff0ef          	jal	80001ec6 <yield>
    800026aa:	b765                	j	80002652 <usertrap+0xae>

00000000800026ac <kerneltrap>:
{
    800026ac:	7179                	addi	sp,sp,-48
    800026ae:	f406                	sd	ra,40(sp)
    800026b0:	f022                	sd	s0,32(sp)
    800026b2:	ec26                	sd	s1,24(sp)
    800026b4:	e84a                	sd	s2,16(sp)
    800026b6:	e44e                	sd	s3,8(sp)
    800026b8:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    800026ba:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800026be:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    800026c2:	142029f3          	csrr	s3,scause
  if ((sstatus & SSTATUS_SPP) == 0)
    800026c6:	1004f793          	andi	a5,s1,256
    800026ca:	c795                	beqz	a5,800026f6 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800026cc:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800026d0:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    800026d2:	eb85                	bnez	a5,80002702 <kerneltrap+0x56>
  if ((which_dev = devintr()) == 0) {
    800026d4:	e5dff0ef          	jal	80002530 <devintr>
    800026d8:	c91d                	beqz	a0,8000270e <kerneltrap+0x62>
  if (which_dev == 2 && myproc() != 0)
    800026da:	4789                	li	a5,2
    800026dc:	04f50a63          	beq	a0,a5,80002730 <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r"(x));
    800026e0:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800026e4:	10049073          	csrw	sstatus,s1
}
    800026e8:	70a2                	ld	ra,40(sp)
    800026ea:	7402                	ld	s0,32(sp)
    800026ec:	64e2                	ld	s1,24(sp)
    800026ee:	6942                	ld	s2,16(sp)
    800026f0:	69a2                	ld	s3,8(sp)
    800026f2:	6145                	addi	sp,sp,48
    800026f4:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800026f6:	00005517          	auipc	a0,0x5
    800026fa:	c1250513          	addi	a0,a0,-1006 # 80007308 <etext+0x308>
    800026fe:	8f2fe0ef          	jal	800007f0 <panic>
    panic("kerneltrap: interrupts enabled");
    80002702:	00005517          	auipc	a0,0x5
    80002706:	c2e50513          	addi	a0,a0,-978 # 80007330 <etext+0x330>
    8000270a:	8e6fe0ef          	jal	800007f0 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    8000270e:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80002712:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80002716:	85ce                	mv	a1,s3
    80002718:	00005517          	auipc	a0,0x5
    8000271c:	c3850513          	addi	a0,a0,-968 # 80007350 <etext+0x350>
    80002720:	debfd0ef          	jal	8000050a <printk>
    panic("kerneltrap");
    80002724:	00005517          	auipc	a0,0x5
    80002728:	c5450513          	addi	a0,a0,-940 # 80007378 <etext+0x378>
    8000272c:	8c4fe0ef          	jal	800007f0 <panic>
  if (which_dev == 2 && myproc() != 0)
    80002730:	9b2ff0ef          	jal	800018e2 <myproc>
    80002734:	d555                	beqz	a0,800026e0 <kerneltrap+0x34>
    yield();
    80002736:	f90ff0ef          	jal	80001ec6 <yield>
    8000273a:	b75d                	j	800026e0 <kerneltrap+0x34>

000000008000273c <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    8000273c:	1101                	addi	sp,sp,-32
    8000273e:	ec06                	sd	ra,24(sp)
    80002740:	e822                	sd	s0,16(sp)
    80002742:	e426                	sd	s1,8(sp)
    80002744:	1000                	addi	s0,sp,32
    80002746:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002748:	99aff0ef          	jal	800018e2 <myproc>
  switch (n) {
    8000274c:	4795                	li	a5,5
    8000274e:	0497e163          	bltu	a5,s1,80002790 <argraw+0x54>
    80002752:	048a                	slli	s1,s1,0x2
    80002754:	00005717          	auipc	a4,0x5
    80002758:	0dc70713          	addi	a4,a4,220 # 80007830 <states.0+0x30>
    8000275c:	94ba                	add	s1,s1,a4
    8000275e:	409c                	lw	a5,0(s1)
    80002760:	97ba                	add	a5,a5,a4
    80002762:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002764:	6d3c                	ld	a5,88(a0)
    80002766:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002768:	60e2                	ld	ra,24(sp)
    8000276a:	6442                	ld	s0,16(sp)
    8000276c:	64a2                	ld	s1,8(sp)
    8000276e:	6105                	addi	sp,sp,32
    80002770:	8082                	ret
    return p->trapframe->a1;
    80002772:	6d3c                	ld	a5,88(a0)
    80002774:	7fa8                	ld	a0,120(a5)
    80002776:	bfcd                	j	80002768 <argraw+0x2c>
    return p->trapframe->a2;
    80002778:	6d3c                	ld	a5,88(a0)
    8000277a:	63c8                	ld	a0,128(a5)
    8000277c:	b7f5                	j	80002768 <argraw+0x2c>
    return p->trapframe->a3;
    8000277e:	6d3c                	ld	a5,88(a0)
    80002780:	67c8                	ld	a0,136(a5)
    80002782:	b7dd                	j	80002768 <argraw+0x2c>
    return p->trapframe->a4;
    80002784:	6d3c                	ld	a5,88(a0)
    80002786:	6bc8                	ld	a0,144(a5)
    80002788:	b7c5                	j	80002768 <argraw+0x2c>
    return p->trapframe->a5;
    8000278a:	6d3c                	ld	a5,88(a0)
    8000278c:	6fc8                	ld	a0,152(a5)
    8000278e:	bfe9                	j	80002768 <argraw+0x2c>
  panic("argraw");
    80002790:	00005517          	auipc	a0,0x5
    80002794:	bf850513          	addi	a0,a0,-1032 # 80007388 <etext+0x388>
    80002798:	858fe0ef          	jal	800007f0 <panic>

000000008000279c <fetchaddr>:
{
    8000279c:	1101                	addi	sp,sp,-32
    8000279e:	ec06                	sd	ra,24(sp)
    800027a0:	e822                	sd	s0,16(sp)
    800027a2:	e426                	sd	s1,8(sp)
    800027a4:	e04a                	sd	s2,0(sp)
    800027a6:	1000                	addi	s0,sp,32
    800027a8:	84aa                	mv	s1,a0
    800027aa:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800027ac:	936ff0ef          	jal	800018e2 <myproc>
  if (addr >= p->sz ||
    800027b0:	652c                	ld	a1,72(a0)
    800027b2:	02b4f663          	bgeu	s1,a1,800027de <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    800027b6:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    800027ba:	02f5e463          	bltu	a1,a5,800027e2 <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    800027be:	4721                	li	a4,8
    800027c0:	86a6                	mv	a3,s1
    800027c2:	864a                	mv	a2,s2
    800027c4:	6928                	ld	a0,80(a0)
    800027c6:	e3ffe0ef          	jal	80001604 <copyin>
    800027ca:	00a03533          	snez	a0,a0
    800027ce:	40a00533          	neg	a0,a0
}
    800027d2:	60e2                	ld	ra,24(sp)
    800027d4:	6442                	ld	s0,16(sp)
    800027d6:	64a2                	ld	s1,8(sp)
    800027d8:	6902                	ld	s2,0(sp)
    800027da:	6105                	addi	sp,sp,32
    800027dc:	8082                	ret
    return -1;
    800027de:	557d                	li	a0,-1
    800027e0:	bfcd                	j	800027d2 <fetchaddr+0x36>
    800027e2:	557d                	li	a0,-1
    800027e4:	b7fd                	j	800027d2 <fetchaddr+0x36>

00000000800027e6 <fetchstr>:
{
    800027e6:	7179                	addi	sp,sp,-48
    800027e8:	f406                	sd	ra,40(sp)
    800027ea:	f022                	sd	s0,32(sp)
    800027ec:	ec26                	sd	s1,24(sp)
    800027ee:	e84a                	sd	s2,16(sp)
    800027f0:	e44e                	sd	s3,8(sp)
    800027f2:	1800                	addi	s0,sp,48
    800027f4:	892a                	mv	s2,a0
    800027f6:	84ae                	mv	s1,a1
    800027f8:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    800027fa:	8e8ff0ef          	jal	800018e2 <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    800027fe:	874e                	mv	a4,s3
    80002800:	86ca                	mv	a3,s2
    80002802:	8626                	mv	a2,s1
    80002804:	652c                	ld	a1,72(a0)
    80002806:	6928                	ld	a0,80(a0)
    80002808:	e93fe0ef          	jal	8000169a <copyinstr>
    8000280c:	00054c63          	bltz	a0,80002824 <fetchstr+0x3e>
  return strlen(buf);
    80002810:	8526                	mv	a0,s1
    80002812:	df2fe0ef          	jal	80000e04 <strlen>
}
    80002816:	70a2                	ld	ra,40(sp)
    80002818:	7402                	ld	s0,32(sp)
    8000281a:	64e2                	ld	s1,24(sp)
    8000281c:	6942                	ld	s2,16(sp)
    8000281e:	69a2                	ld	s3,8(sp)
    80002820:	6145                	addi	sp,sp,48
    80002822:	8082                	ret
    return -1;
    80002824:	557d                	li	a0,-1
    80002826:	bfc5                	j	80002816 <fetchstr+0x30>

0000000080002828 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002828:	1101                	addi	sp,sp,-32
    8000282a:	ec06                	sd	ra,24(sp)
    8000282c:	e822                	sd	s0,16(sp)
    8000282e:	e426                	sd	s1,8(sp)
    80002830:	1000                	addi	s0,sp,32
    80002832:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002834:	f09ff0ef          	jal	8000273c <argraw>
    80002838:	c088                	sw	a0,0(s1)
}
    8000283a:	60e2                	ld	ra,24(sp)
    8000283c:	6442                	ld	s0,16(sp)
    8000283e:	64a2                	ld	s1,8(sp)
    80002840:	6105                	addi	sp,sp,32
    80002842:	8082                	ret

0000000080002844 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002844:	1101                	addi	sp,sp,-32
    80002846:	ec06                	sd	ra,24(sp)
    80002848:	e822                	sd	s0,16(sp)
    8000284a:	e426                	sd	s1,8(sp)
    8000284c:	1000                	addi	s0,sp,32
    8000284e:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002850:	eedff0ef          	jal	8000273c <argraw>
    80002854:	e088                	sd	a0,0(s1)
}
    80002856:	60e2                	ld	ra,24(sp)
    80002858:	6442                	ld	s0,16(sp)
    8000285a:	64a2                	ld	s1,8(sp)
    8000285c:	6105                	addi	sp,sp,32
    8000285e:	8082                	ret

0000000080002860 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002860:	7179                	addi	sp,sp,-48
    80002862:	f406                	sd	ra,40(sp)
    80002864:	f022                	sd	s0,32(sp)
    80002866:	ec26                	sd	s1,24(sp)
    80002868:	e84a                	sd	s2,16(sp)
    8000286a:	1800                	addi	s0,sp,48
    8000286c:	84ae                	mv	s1,a1
    8000286e:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002870:	fd840593          	addi	a1,s0,-40
    80002874:	fd1ff0ef          	jal	80002844 <argaddr>
  return fetchstr(addr, buf, max);
    80002878:	864a                	mv	a2,s2
    8000287a:	85a6                	mv	a1,s1
    8000287c:	fd843503          	ld	a0,-40(s0)
    80002880:	f67ff0ef          	jal	800027e6 <fetchstr>
}
    80002884:	70a2                	ld	ra,40(sp)
    80002886:	7402                	ld	s0,32(sp)
    80002888:	64e2                	ld	s1,24(sp)
    8000288a:	6942                	ld	s2,16(sp)
    8000288c:	6145                	addi	sp,sp,48
    8000288e:	8082                	ret

0000000080002890 <syscall>:
  [SYS_trace]   "trace", 
};

void
syscall(void)
{
    80002890:	7179                	addi	sp,sp,-48
    80002892:	f406                	sd	ra,40(sp)
    80002894:	f022                	sd	s0,32(sp)
    80002896:	ec26                	sd	s1,24(sp)
    80002898:	e84a                	sd	s2,16(sp)
    8000289a:	e44e                	sd	s3,8(sp)
    8000289c:	1800                	addi	s0,sp,48
  int num;
  struct proc *p = myproc();
    8000289e:	844ff0ef          	jal	800018e2 <myproc>
    800028a2:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    800028a4:	05853903          	ld	s2,88(a0)
    800028a8:	0a893783          	ld	a5,168(s2)
    800028ac:	0007899b          	sext.w	s3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    800028b0:	37fd                	addiw	a5,a5,-1
    800028b2:	4759                	li	a4,22
    800028b4:	04f76463          	bltu	a4,a5,800028fc <syscall+0x6c>
    800028b8:	00399713          	slli	a4,s3,0x3
    800028bc:	00005797          	auipc	a5,0x5
    800028c0:	f8c78793          	addi	a5,a5,-116 # 80007848 <syscalls>
    800028c4:	97ba                	add	a5,a5,a4
    800028c6:	639c                	ld	a5,0(a5)
    800028c8:	cb95                	beqz	a5,800028fc <syscall+0x6c>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    800028ca:	9782                	jalr	a5
    800028cc:	06a93823          	sd	a0,112(s2)
    if((p->tracemask & (1 << num)) != 0) { 
    800028d0:	58dc                	lw	a5,52(s1)
    800028d2:	4137d7bb          	sraw	a5,a5,s3
    800028d6:	8b85                	andi	a5,a5,1
    800028d8:	cf9d                	beqz	a5,80002916 <syscall+0x86>
      printk("%d: syscall %s -> %ld\n", p->pid, syscall_names[num], p->trapframe->a0); 
    800028da:	6cb8                	ld	a4,88(s1)
    800028dc:	098e                	slli	s3,s3,0x3
    800028de:	00005797          	auipc	a5,0x5
    800028e2:	f6a78793          	addi	a5,a5,-150 # 80007848 <syscalls>
    800028e6:	97ce                	add	a5,a5,s3
    800028e8:	7b34                	ld	a3,112(a4)
    800028ea:	63f0                	ld	a2,192(a5)
    800028ec:	588c                	lw	a1,48(s1)
    800028ee:	00005517          	auipc	a0,0x5
    800028f2:	aa250513          	addi	a0,a0,-1374 # 80007390 <etext+0x390>
    800028f6:	c15fd0ef          	jal	8000050a <printk>
    800028fa:	a831                	j	80002916 <syscall+0x86>
    }
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    800028fc:	86ce                	mv	a3,s3
    800028fe:	15848613          	addi	a2,s1,344
    80002902:	588c                	lw	a1,48(s1)
    80002904:	00005517          	auipc	a0,0x5
    80002908:	aa450513          	addi	a0,a0,-1372 # 800073a8 <etext+0x3a8>
    8000290c:	bfffd0ef          	jal	8000050a <printk>
    p->trapframe->a0 = -1;
    80002910:	6cbc                	ld	a5,88(s1)
    80002912:	577d                	li	a4,-1
    80002914:	fbb8                	sd	a4,112(a5)
  }
}
    80002916:	70a2                	ld	ra,40(sp)
    80002918:	7402                	ld	s0,32(sp)
    8000291a:	64e2                	ld	s1,24(sp)
    8000291c:	6942                	ld	s2,16(sp)
    8000291e:	69a2                	ld	s3,8(sp)
    80002920:	6145                	addi	sp,sp,48
    80002922:	8082                	ret

0000000080002924 <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002924:	1101                	addi	sp,sp,-32
    80002926:	ec06                	sd	ra,24(sp)
    80002928:	e822                	sd	s0,16(sp)
    8000292a:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    8000292c:	fec40593          	addi	a1,s0,-20
    80002930:	4501                	li	a0,0
    80002932:	ef7ff0ef          	jal	80002828 <argint>
  kexit(n);
    80002936:	fec42503          	lw	a0,-20(s0)
    8000293a:	ee0ff0ef          	jal	8000201a <kexit>
  return 0; // not reached
}
    8000293e:	4501                	li	a0,0
    80002940:	60e2                	ld	ra,24(sp)
    80002942:	6442                	ld	s0,16(sp)
    80002944:	6105                	addi	sp,sp,32
    80002946:	8082                	ret

0000000080002948 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002948:	1141                	addi	sp,sp,-16
    8000294a:	e406                	sd	ra,8(sp)
    8000294c:	e022                	sd	s0,0(sp)
    8000294e:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002950:	f93fe0ef          	jal	800018e2 <myproc>
}
    80002954:	5908                	lw	a0,48(a0)
    80002956:	60a2                	ld	ra,8(sp)
    80002958:	6402                	ld	s0,0(sp)
    8000295a:	0141                	addi	sp,sp,16
    8000295c:	8082                	ret

000000008000295e <sys_fork>:

uint64
sys_fork(void)
{
    8000295e:	1141                	addi	sp,sp,-16
    80002960:	e406                	sd	ra,8(sp)
    80002962:	e022                	sd	s0,0(sp)
    80002964:	0800                	addi	s0,sp,16
  return kfork();
    80002966:	adcff0ef          	jal	80001c42 <kfork>
}
    8000296a:	60a2                	ld	ra,8(sp)
    8000296c:	6402                	ld	s0,0(sp)
    8000296e:	0141                	addi	sp,sp,16
    80002970:	8082                	ret

0000000080002972 <sys_wait>:

uint64
sys_wait(void)
{
    80002972:	1101                	addi	sp,sp,-32
    80002974:	ec06                	sd	ra,24(sp)
    80002976:	e822                	sd	s0,16(sp)
    80002978:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    8000297a:	fe840593          	addi	a1,s0,-24
    8000297e:	4501                	li	a0,0
    80002980:	ec5ff0ef          	jal	80002844 <argaddr>
  return kwait(p);
    80002984:	fe843503          	ld	a0,-24(s0)
    80002988:	feeff0ef          	jal	80002176 <kwait>
}
    8000298c:	60e2                	ld	ra,24(sp)
    8000298e:	6442                	ld	s0,16(sp)
    80002990:	6105                	addi	sp,sp,32
    80002992:	8082                	ret

0000000080002994 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002994:	7179                	addi	sp,sp,-48
    80002996:	f406                	sd	ra,40(sp)
    80002998:	f022                	sd	s0,32(sp)
    8000299a:	ec26                	sd	s1,24(sp)
    8000299c:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    8000299e:	fd840593          	addi	a1,s0,-40
    800029a2:	4501                	li	a0,0
    800029a4:	e85ff0ef          	jal	80002828 <argint>
  argint(1, &t);
    800029a8:	fdc40593          	addi	a1,s0,-36
    800029ac:	4505                	li	a0,1
    800029ae:	e7bff0ef          	jal	80002828 <argint>
  addr = myproc()->sz;
    800029b2:	f31fe0ef          	jal	800018e2 <myproc>
    800029b6:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    800029b8:	fdc42703          	lw	a4,-36(s0)
    800029bc:	4785                	li	a5,1
    800029be:	02f70763          	beq	a4,a5,800029ec <sys_sbrk+0x58>
    800029c2:	fd842783          	lw	a5,-40(s0)
    800029c6:	0207c363          	bltz	a5,800029ec <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    800029ca:	97a6                	add	a5,a5,s1
    800029cc:	0297ee63          	bltu	a5,s1,80002a08 <sys_sbrk+0x74>
      return -1;
    if (addr + n > TRAPFRAME)
    800029d0:	02000737          	lui	a4,0x2000
    800029d4:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    800029d6:	0736                	slli	a4,a4,0xd
    800029d8:	02f76a63          	bltu	a4,a5,80002a0c <sys_sbrk+0x78>
      return -1;
    myproc()->sz += n;
    800029dc:	f07fe0ef          	jal	800018e2 <myproc>
    800029e0:	fd842703          	lw	a4,-40(s0)
    800029e4:	653c                	ld	a5,72(a0)
    800029e6:	97ba                	add	a5,a5,a4
    800029e8:	e53c                	sd	a5,72(a0)
    800029ea:	a039                	j	800029f8 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    800029ec:	fd842503          	lw	a0,-40(s0)
    800029f0:	9f0ff0ef          	jal	80001be0 <growproc>
    800029f4:	00054863          	bltz	a0,80002a04 <sys_sbrk+0x70>
  }
  return addr;
}
    800029f8:	8526                	mv	a0,s1
    800029fa:	70a2                	ld	ra,40(sp)
    800029fc:	7402                	ld	s0,32(sp)
    800029fe:	64e2                	ld	s1,24(sp)
    80002a00:	6145                	addi	sp,sp,48
    80002a02:	8082                	ret
      return -1;
    80002a04:	54fd                	li	s1,-1
    80002a06:	bfcd                	j	800029f8 <sys_sbrk+0x64>
      return -1;
    80002a08:	54fd                	li	s1,-1
    80002a0a:	b7fd                	j	800029f8 <sys_sbrk+0x64>
      return -1;
    80002a0c:	54fd                	li	s1,-1
    80002a0e:	b7ed                	j	800029f8 <sys_sbrk+0x64>

0000000080002a10 <sys_pause>:

uint64
sys_pause(void)
{
    80002a10:	7139                	addi	sp,sp,-64
    80002a12:	fc06                	sd	ra,56(sp)
    80002a14:	f822                	sd	s0,48(sp)
    80002a16:	ec4e                	sd	s3,24(sp)
    80002a18:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002a1a:	fcc40593          	addi	a1,s0,-52
    80002a1e:	4501                	li	a0,0
    80002a20:	e09ff0ef          	jal	80002828 <argint>
  if (n < 0)
    80002a24:	fcc42783          	lw	a5,-52(s0)
    80002a28:	0607cf63          	bltz	a5,80002aa6 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80002a2c:	00016517          	auipc	a0,0x16
    80002a30:	8bc50513          	addi	a0,a0,-1860 # 800182e8 <tickslock>
    80002a34:	99cfe0ef          	jal	80000bd0 <acquire>
  ticks0 = ticks;
    80002a38:	00008997          	auipc	s3,0x8
    80002a3c:	9809a983          	lw	s3,-1664(s3) # 8000a3b8 <ticks>
  while (ticks - ticks0 < n) {
    80002a40:	fcc42783          	lw	a5,-52(s0)
    80002a44:	c7a9                	beqz	a5,80002a8e <sys_pause+0x7e>
    80002a46:	f426                	sd	s1,40(sp)
    80002a48:	f04a                	sd	s2,32(sp)
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80002a4a:	00008917          	auipc	s2,0x8
    80002a4e:	96e90913          	addi	s2,s2,-1682 # 8000a3b8 <ticks>
    release(&tickslock);
    80002a52:	00016497          	auipc	s1,0x16
    80002a56:	89648493          	addi	s1,s1,-1898 # 800182e8 <tickslock>
    if (killed(myproc())) {
    80002a5a:	e89fe0ef          	jal	800018e2 <myproc>
    80002a5e:	eeeff0ef          	jal	8000214c <killed>
    80002a62:	e529                	bnez	a0,80002aac <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80002a64:	854a                	mv	a0,s2
    80002a66:	c8cff0ef          	jal	80001ef2 <sleep_prepare>
    release(&tickslock);
    80002a6a:	8526                	mv	a0,s1
    80002a6c:	9f0fe0ef          	jal	80000c5c <release>
    sleep();
    80002a70:	cbeff0ef          	jal	80001f2e <sleep>
    acquire(&tickslock);
    80002a74:	8526                	mv	a0,s1
    80002a76:	95afe0ef          	jal	80000bd0 <acquire>
  while (ticks - ticks0 < n) {
    80002a7a:	00092783          	lw	a5,0(s2)
    80002a7e:	413787bb          	subw	a5,a5,s3
    80002a82:	fcc42703          	lw	a4,-52(s0)
    80002a86:	fce7eae3          	bltu	a5,a4,80002a5a <sys_pause+0x4a>
    80002a8a:	74a2                	ld	s1,40(sp)
    80002a8c:	7902                	ld	s2,32(sp)
  }
  release(&tickslock);
    80002a8e:	00016517          	auipc	a0,0x16
    80002a92:	85a50513          	addi	a0,a0,-1958 # 800182e8 <tickslock>
    80002a96:	9c6fe0ef          	jal	80000c5c <release>
  return 0;
    80002a9a:	4501                	li	a0,0
}
    80002a9c:	70e2                	ld	ra,56(sp)
    80002a9e:	7442                	ld	s0,48(sp)
    80002aa0:	69e2                	ld	s3,24(sp)
    80002aa2:	6121                	addi	sp,sp,64
    80002aa4:	8082                	ret
    n = 0;
    80002aa6:	fc042623          	sw	zero,-52(s0)
    80002aaa:	b749                	j	80002a2c <sys_pause+0x1c>
      release(&tickslock);
    80002aac:	00016517          	auipc	a0,0x16
    80002ab0:	83c50513          	addi	a0,a0,-1988 # 800182e8 <tickslock>
    80002ab4:	9a8fe0ef          	jal	80000c5c <release>
      return -1;
    80002ab8:	557d                	li	a0,-1
    80002aba:	74a2                	ld	s1,40(sp)
    80002abc:	7902                	ld	s2,32(sp)
    80002abe:	bff9                	j	80002a9c <sys_pause+0x8c>

0000000080002ac0 <sys_kill>:

uint64
sys_kill(void)
{
    80002ac0:	1101                	addi	sp,sp,-32
    80002ac2:	ec06                	sd	ra,24(sp)
    80002ac4:	e822                	sd	s0,16(sp)
    80002ac6:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002ac8:	fec40593          	addi	a1,s0,-20
    80002acc:	4501                	li	a0,0
    80002ace:	d5bff0ef          	jal	80002828 <argint>
  return kkill(pid);
    80002ad2:	fec42503          	lw	a0,-20(s0)
    80002ad6:	de6ff0ef          	jal	800020bc <kkill>
}
    80002ada:	60e2                	ld	ra,24(sp)
    80002adc:	6442                	ld	s0,16(sp)
    80002ade:	6105                	addi	sp,sp,32
    80002ae0:	8082                	ret

0000000080002ae2 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002ae2:	1101                	addi	sp,sp,-32
    80002ae4:	ec06                	sd	ra,24(sp)
    80002ae6:	e822                	sd	s0,16(sp)
    80002ae8:	e426                	sd	s1,8(sp)
    80002aea:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002aec:	00015517          	auipc	a0,0x15
    80002af0:	7fc50513          	addi	a0,a0,2044 # 800182e8 <tickslock>
    80002af4:	8dcfe0ef          	jal	80000bd0 <acquire>
  xticks = ticks;
    80002af8:	00008497          	auipc	s1,0x8
    80002afc:	8c04a483          	lw	s1,-1856(s1) # 8000a3b8 <ticks>
  release(&tickslock);
    80002b00:	00015517          	auipc	a0,0x15
    80002b04:	7e850513          	addi	a0,a0,2024 # 800182e8 <tickslock>
    80002b08:	954fe0ef          	jal	80000c5c <release>
  return xticks;
}
    80002b0c:	02049513          	slli	a0,s1,0x20
    80002b10:	9101                	srli	a0,a0,0x20
    80002b12:	60e2                	ld	ra,24(sp)
    80002b14:	6442                	ld	s0,16(sp)
    80002b16:	64a2                	ld	s1,8(sp)
    80002b18:	6105                	addi	sp,sp,32
    80002b1a:	8082                	ret

0000000080002b1c <sys_trace>:

uint64
sys_trace(void)
{
    80002b1c:	1101                	addi	sp,sp,-32
    80002b1e:	ec06                	sd	ra,24(sp)
    80002b20:	e822                	sd	s0,16(sp)
    80002b22:	1000                	addi	s0,sp,32
  int mask;
  argint(0, &mask);
    80002b24:	fec40593          	addi	a1,s0,-20
    80002b28:	4501                	li	a0,0
    80002b2a:	cffff0ef          	jal	80002828 <argint>
  myproc()->tracemask = mask;
    80002b2e:	db5fe0ef          	jal	800018e2 <myproc>
    80002b32:	fec42783          	lw	a5,-20(s0)
    80002b36:	d95c                	sw	a5,52(a0)
  return 0;
    80002b38:	4501                	li	a0,0
    80002b3a:	60e2                	ld	ra,24(sp)
    80002b3c:	6442                	ld	s0,16(sp)
    80002b3e:	6105                	addi	sp,sp,32
    80002b40:	8082                	ret

0000000080002b42 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002b42:	7179                	addi	sp,sp,-48
    80002b44:	f406                	sd	ra,40(sp)
    80002b46:	f022                	sd	s0,32(sp)
    80002b48:	ec26                	sd	s1,24(sp)
    80002b4a:	e84a                	sd	s2,16(sp)
    80002b4c:	e44e                	sd	s3,8(sp)
    80002b4e:	e052                	sd	s4,0(sp)
    80002b50:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002b52:	00005597          	auipc	a1,0x5
    80002b56:	91e58593          	addi	a1,a1,-1762 # 80007470 <etext+0x470>
    80002b5a:	00015517          	auipc	a0,0x15
    80002b5e:	7a650513          	addi	a0,a0,1958 # 80018300 <bcache>
    80002b62:	ff9fd0ef          	jal	80000b5a <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002b66:	0001d797          	auipc	a5,0x1d
    80002b6a:	79a78793          	addi	a5,a5,1946 # 80020300 <bcache+0x8000>
    80002b6e:	0001e717          	auipc	a4,0x1e
    80002b72:	9fa70713          	addi	a4,a4,-1542 # 80020568 <bcache+0x8268>
    80002b76:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002b7a:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002b7e:	00015497          	auipc	s1,0x15
    80002b82:	79a48493          	addi	s1,s1,1946 # 80018318 <bcache+0x18>
    b->next = bcache.head.next;
    80002b86:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002b88:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002b8a:	00005a17          	auipc	s4,0x5
    80002b8e:	8eea0a13          	addi	s4,s4,-1810 # 80007478 <etext+0x478>
    b->next = bcache.head.next;
    80002b92:	2b893783          	ld	a5,696(s2)
    80002b96:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002b98:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002b9c:	85d2                	mv	a1,s4
    80002b9e:	01048513          	addi	a0,s1,16
    80002ba2:	414010ef          	jal	80003fb6 <initsleeplock>
    bcache.head.next->prev = b;
    80002ba6:	2b893783          	ld	a5,696(s2)
    80002baa:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002bac:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002bb0:	45848493          	addi	s1,s1,1112
    80002bb4:	fd349fe3          	bne	s1,s3,80002b92 <binit+0x50>
  }
}
    80002bb8:	70a2                	ld	ra,40(sp)
    80002bba:	7402                	ld	s0,32(sp)
    80002bbc:	64e2                	ld	s1,24(sp)
    80002bbe:	6942                	ld	s2,16(sp)
    80002bc0:	69a2                	ld	s3,8(sp)
    80002bc2:	6a02                	ld	s4,0(sp)
    80002bc4:	6145                	addi	sp,sp,48
    80002bc6:	8082                	ret

0000000080002bc8 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002bc8:	7179                	addi	sp,sp,-48
    80002bca:	f406                	sd	ra,40(sp)
    80002bcc:	f022                	sd	s0,32(sp)
    80002bce:	ec26                	sd	s1,24(sp)
    80002bd0:	e84a                	sd	s2,16(sp)
    80002bd2:	e44e                	sd	s3,8(sp)
    80002bd4:	1800                	addi	s0,sp,48
    80002bd6:	892a                	mv	s2,a0
    80002bd8:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002bda:	00015517          	auipc	a0,0x15
    80002bde:	72650513          	addi	a0,a0,1830 # 80018300 <bcache>
    80002be2:	feffd0ef          	jal	80000bd0 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002be6:	0001e497          	auipc	s1,0x1e
    80002bea:	9d24b483          	ld	s1,-1582(s1) # 800205b8 <bcache+0x82b8>
    80002bee:	0001e797          	auipc	a5,0x1e
    80002bf2:	97a78793          	addi	a5,a5,-1670 # 80020568 <bcache+0x8268>
    80002bf6:	02f48b63          	beq	s1,a5,80002c2c <bread+0x64>
    80002bfa:	873e                	mv	a4,a5
    80002bfc:	a021                	j	80002c04 <bread+0x3c>
    80002bfe:	68a4                	ld	s1,80(s1)
    80002c00:	02e48663          	beq	s1,a4,80002c2c <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    80002c04:	449c                	lw	a5,8(s1)
    80002c06:	ff279ce3          	bne	a5,s2,80002bfe <bread+0x36>
    80002c0a:	44dc                	lw	a5,12(s1)
    80002c0c:	ff3799e3          	bne	a5,s3,80002bfe <bread+0x36>
      b->refcnt++;
    80002c10:	40bc                	lw	a5,64(s1)
    80002c12:	2785                	addiw	a5,a5,1
    80002c14:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002c16:	00015517          	auipc	a0,0x15
    80002c1a:	6ea50513          	addi	a0,a0,1770 # 80018300 <bcache>
    80002c1e:	83efe0ef          	jal	80000c5c <release>
      acquiresleep(&b->lock);
    80002c22:	01048513          	addi	a0,s1,16
    80002c26:	3c6010ef          	jal	80003fec <acquiresleep>
      return b;
    80002c2a:	a889                	j	80002c7c <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002c2c:	0001e497          	auipc	s1,0x1e
    80002c30:	9844b483          	ld	s1,-1660(s1) # 800205b0 <bcache+0x82b0>
    80002c34:	0001e797          	auipc	a5,0x1e
    80002c38:	93478793          	addi	a5,a5,-1740 # 80020568 <bcache+0x8268>
    80002c3c:	00f48863          	beq	s1,a5,80002c4c <bread+0x84>
    80002c40:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    80002c42:	40bc                	lw	a5,64(s1)
    80002c44:	cb91                	beqz	a5,80002c58 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002c46:	64a4                	ld	s1,72(s1)
    80002c48:	fee49de3          	bne	s1,a4,80002c42 <bread+0x7a>
  panic("bget: no buffers");
    80002c4c:	00005517          	auipc	a0,0x5
    80002c50:	83450513          	addi	a0,a0,-1996 # 80007480 <etext+0x480>
    80002c54:	b9dfd0ef          	jal	800007f0 <panic>
      b->dev = dev;
    80002c58:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002c5c:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002c60:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002c64:	4785                	li	a5,1
    80002c66:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002c68:	00015517          	auipc	a0,0x15
    80002c6c:	69850513          	addi	a0,a0,1688 # 80018300 <bcache>
    80002c70:	fedfd0ef          	jal	80000c5c <release>
      acquiresleep(&b->lock);
    80002c74:	01048513          	addi	a0,s1,16
    80002c78:	374010ef          	jal	80003fec <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002c7c:	409c                	lw	a5,0(s1)
    80002c7e:	cb89                	beqz	a5,80002c90 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002c80:	8526                	mv	a0,s1
    80002c82:	70a2                	ld	ra,40(sp)
    80002c84:	7402                	ld	s0,32(sp)
    80002c86:	64e2                	ld	s1,24(sp)
    80002c88:	6942                	ld	s2,16(sp)
    80002c8a:	69a2                	ld	s3,8(sp)
    80002c8c:	6145                	addi	sp,sp,48
    80002c8e:	8082                	ret
    virtio_disk_rw(b, 0);
    80002c90:	4581                	li	a1,0
    80002c92:	8526                	mv	a0,s1
    80002c94:	4a5020ef          	jal	80005938 <virtio_disk_rw>
    b->valid = 1;
    80002c98:	4785                	li	a5,1
    80002c9a:	c09c                	sw	a5,0(s1)
  return b;
    80002c9c:	b7d5                	j	80002c80 <bread+0xb8>

0000000080002c9e <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80002c9e:	1101                	addi	sp,sp,-32
    80002ca0:	ec06                	sd	ra,24(sp)
    80002ca2:	e822                	sd	s0,16(sp)
    80002ca4:	e426                	sd	s1,8(sp)
    80002ca6:	1000                	addi	s0,sp,32
    80002ca8:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002caa:	0541                	addi	a0,a0,16
    80002cac:	3cc010ef          	jal	80004078 <holdingsleep>
    80002cb0:	c911                	beqz	a0,80002cc4 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002cb2:	4585                	li	a1,1
    80002cb4:	8526                	mv	a0,s1
    80002cb6:	483020ef          	jal	80005938 <virtio_disk_rw>
}
    80002cba:	60e2                	ld	ra,24(sp)
    80002cbc:	6442                	ld	s0,16(sp)
    80002cbe:	64a2                	ld	s1,8(sp)
    80002cc0:	6105                	addi	sp,sp,32
    80002cc2:	8082                	ret
    panic("bwrite");
    80002cc4:	00004517          	auipc	a0,0x4
    80002cc8:	7d450513          	addi	a0,a0,2004 # 80007498 <etext+0x498>
    80002ccc:	b25fd0ef          	jal	800007f0 <panic>

0000000080002cd0 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002cd0:	1101                	addi	sp,sp,-32
    80002cd2:	ec06                	sd	ra,24(sp)
    80002cd4:	e822                	sd	s0,16(sp)
    80002cd6:	e426                	sd	s1,8(sp)
    80002cd8:	e04a                	sd	s2,0(sp)
    80002cda:	1000                	addi	s0,sp,32
    80002cdc:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002cde:	01050913          	addi	s2,a0,16
    80002ce2:	854a                	mv	a0,s2
    80002ce4:	394010ef          	jal	80004078 <holdingsleep>
    80002ce8:	c135                	beqz	a0,80002d4c <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002cea:	854a                	mv	a0,s2
    80002cec:	354010ef          	jal	80004040 <releasesleep>

  acquire(&bcache.lock);
    80002cf0:	00015517          	auipc	a0,0x15
    80002cf4:	61050513          	addi	a0,a0,1552 # 80018300 <bcache>
    80002cf8:	ed9fd0ef          	jal	80000bd0 <acquire>
  b->refcnt--;
    80002cfc:	40bc                	lw	a5,64(s1)
    80002cfe:	37fd                	addiw	a5,a5,-1
    80002d00:	0007871b          	sext.w	a4,a5
    80002d04:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002d06:	e71d                	bnez	a4,80002d34 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002d08:	68b8                	ld	a4,80(s1)
    80002d0a:	64bc                	ld	a5,72(s1)
    80002d0c:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002d0e:	68b8                	ld	a4,80(s1)
    80002d10:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002d12:	0001d797          	auipc	a5,0x1d
    80002d16:	5ee78793          	addi	a5,a5,1518 # 80020300 <bcache+0x8000>
    80002d1a:	2b87b703          	ld	a4,696(a5)
    80002d1e:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002d20:	0001e717          	auipc	a4,0x1e
    80002d24:	84870713          	addi	a4,a4,-1976 # 80020568 <bcache+0x8268>
    80002d28:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002d2a:	2b87b703          	ld	a4,696(a5)
    80002d2e:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002d30:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    80002d34:	00015517          	auipc	a0,0x15
    80002d38:	5cc50513          	addi	a0,a0,1484 # 80018300 <bcache>
    80002d3c:	f21fd0ef          	jal	80000c5c <release>
}
    80002d40:	60e2                	ld	ra,24(sp)
    80002d42:	6442                	ld	s0,16(sp)
    80002d44:	64a2                	ld	s1,8(sp)
    80002d46:	6902                	ld	s2,0(sp)
    80002d48:	6105                	addi	sp,sp,32
    80002d4a:	8082                	ret
    panic("brelse");
    80002d4c:	00004517          	auipc	a0,0x4
    80002d50:	75450513          	addi	a0,a0,1876 # 800074a0 <etext+0x4a0>
    80002d54:	a9dfd0ef          	jal	800007f0 <panic>

0000000080002d58 <bpin>:

void
bpin(struct buf *b)
{
    80002d58:	1101                	addi	sp,sp,-32
    80002d5a:	ec06                	sd	ra,24(sp)
    80002d5c:	e822                	sd	s0,16(sp)
    80002d5e:	e426                	sd	s1,8(sp)
    80002d60:	1000                	addi	s0,sp,32
    80002d62:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002d64:	00015517          	auipc	a0,0x15
    80002d68:	59c50513          	addi	a0,a0,1436 # 80018300 <bcache>
    80002d6c:	e65fd0ef          	jal	80000bd0 <acquire>
  b->refcnt++;
    80002d70:	40bc                	lw	a5,64(s1)
    80002d72:	2785                	addiw	a5,a5,1
    80002d74:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002d76:	00015517          	auipc	a0,0x15
    80002d7a:	58a50513          	addi	a0,a0,1418 # 80018300 <bcache>
    80002d7e:	edffd0ef          	jal	80000c5c <release>
}
    80002d82:	60e2                	ld	ra,24(sp)
    80002d84:	6442                	ld	s0,16(sp)
    80002d86:	64a2                	ld	s1,8(sp)
    80002d88:	6105                	addi	sp,sp,32
    80002d8a:	8082                	ret

0000000080002d8c <bunpin>:

void
bunpin(struct buf *b)
{
    80002d8c:	1101                	addi	sp,sp,-32
    80002d8e:	ec06                	sd	ra,24(sp)
    80002d90:	e822                	sd	s0,16(sp)
    80002d92:	e426                	sd	s1,8(sp)
    80002d94:	1000                	addi	s0,sp,32
    80002d96:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002d98:	00015517          	auipc	a0,0x15
    80002d9c:	56850513          	addi	a0,a0,1384 # 80018300 <bcache>
    80002da0:	e31fd0ef          	jal	80000bd0 <acquire>
  b->refcnt--;
    80002da4:	40bc                	lw	a5,64(s1)
    80002da6:	37fd                	addiw	a5,a5,-1
    80002da8:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002daa:	00015517          	auipc	a0,0x15
    80002dae:	55650513          	addi	a0,a0,1366 # 80018300 <bcache>
    80002db2:	eabfd0ef          	jal	80000c5c <release>
}
    80002db6:	60e2                	ld	ra,24(sp)
    80002db8:	6442                	ld	s0,16(sp)
    80002dba:	64a2                	ld	s1,8(sp)
    80002dbc:	6105                	addi	sp,sp,32
    80002dbe:	8082                	ret

0000000080002dc0 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002dc0:	1101                	addi	sp,sp,-32
    80002dc2:	ec06                	sd	ra,24(sp)
    80002dc4:	e822                	sd	s0,16(sp)
    80002dc6:	e426                	sd	s1,8(sp)
    80002dc8:	e04a                	sd	s2,0(sp)
    80002dca:	1000                	addi	s0,sp,32
    80002dcc:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002dce:	00d5d59b          	srliw	a1,a1,0xd
    80002dd2:	0001e797          	auipc	a5,0x1e
    80002dd6:	c0a7a783          	lw	a5,-1014(a5) # 800209dc <sb+0x1c>
    80002dda:	9dbd                	addw	a1,a1,a5
    80002ddc:	dedff0ef          	jal	80002bc8 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002de0:	0074f713          	andi	a4,s1,7
    80002de4:	4785                	li	a5,1
    80002de6:	00e797bb          	sllw	a5,a5,a4
  if ((bp->data[bi / 8] & m) == 0)
    80002dea:	14ce                	slli	s1,s1,0x33
    80002dec:	90d9                	srli	s1,s1,0x36
    80002dee:	00950733          	add	a4,a0,s1
    80002df2:	05874703          	lbu	a4,88(a4)
    80002df6:	00e7f6b3          	and	a3,a5,a4
    80002dfa:	c29d                	beqz	a3,80002e20 <bfree+0x60>
    80002dfc:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80002dfe:	94aa                	add	s1,s1,a0
    80002e00:	fff7c793          	not	a5,a5
    80002e04:	8f7d                	and	a4,a4,a5
    80002e06:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002e0a:	07a010ef          	jal	80003e84 <log_write>
  brelse(bp);
    80002e0e:	854a                	mv	a0,s2
    80002e10:	ec1ff0ef          	jal	80002cd0 <brelse>
}
    80002e14:	60e2                	ld	ra,24(sp)
    80002e16:	6442                	ld	s0,16(sp)
    80002e18:	64a2                	ld	s1,8(sp)
    80002e1a:	6902                	ld	s2,0(sp)
    80002e1c:	6105                	addi	sp,sp,32
    80002e1e:	8082                	ret
    panic("freeing free block");
    80002e20:	00004517          	auipc	a0,0x4
    80002e24:	68850513          	addi	a0,a0,1672 # 800074a8 <etext+0x4a8>
    80002e28:	9c9fd0ef          	jal	800007f0 <panic>

0000000080002e2c <balloc>:
{
    80002e2c:	711d                	addi	sp,sp,-96
    80002e2e:	ec86                	sd	ra,88(sp)
    80002e30:	e8a2                	sd	s0,80(sp)
    80002e32:	e4a6                	sd	s1,72(sp)
    80002e34:	1080                	addi	s0,sp,96
  for (b = 0; b < sb.size; b += BPB) {
    80002e36:	0001e797          	auipc	a5,0x1e
    80002e3a:	b8e7a783          	lw	a5,-1138(a5) # 800209c4 <sb+0x4>
    80002e3e:	0e078f63          	beqz	a5,80002f3c <balloc+0x110>
    80002e42:	e0ca                	sd	s2,64(sp)
    80002e44:	fc4e                	sd	s3,56(sp)
    80002e46:	f852                	sd	s4,48(sp)
    80002e48:	f456                	sd	s5,40(sp)
    80002e4a:	f05a                	sd	s6,32(sp)
    80002e4c:	ec5e                	sd	s7,24(sp)
    80002e4e:	e862                	sd	s8,16(sp)
    80002e50:	e466                	sd	s9,8(sp)
    80002e52:	8baa                	mv	s7,a0
    80002e54:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002e56:	0001eb17          	auipc	s6,0x1e
    80002e5a:	b6ab0b13          	addi	s6,s6,-1174 # 800209c0 <sb>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002e5e:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002e60:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002e62:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    80002e64:	6c89                	lui	s9,0x2
    80002e66:	a0b5                	j	80002ed2 <balloc+0xa6>
        bp->data[bi / 8] |= m;           // Mark block in use.
    80002e68:	97ca                	add	a5,a5,s2
    80002e6a:	8e55                	or	a2,a2,a3
    80002e6c:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002e70:	854a                	mv	a0,s2
    80002e72:	012010ef          	jal	80003e84 <log_write>
        brelse(bp);
    80002e76:	854a                	mv	a0,s2
    80002e78:	e59ff0ef          	jal	80002cd0 <brelse>
  bp = bread(dev, bno);
    80002e7c:	85a6                	mv	a1,s1
    80002e7e:	855e                	mv	a0,s7
    80002e80:	d49ff0ef          	jal	80002bc8 <bread>
    80002e84:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002e86:	40000613          	li	a2,1024
    80002e8a:	4581                	li	a1,0
    80002e8c:	05850513          	addi	a0,a0,88
    80002e90:	e05fd0ef          	jal	80000c94 <memset>
  log_write(bp);
    80002e94:	854a                	mv	a0,s2
    80002e96:	7ef000ef          	jal	80003e84 <log_write>
  brelse(bp);
    80002e9a:	854a                	mv	a0,s2
    80002e9c:	e35ff0ef          	jal	80002cd0 <brelse>
}
    80002ea0:	6906                	ld	s2,64(sp)
    80002ea2:	79e2                	ld	s3,56(sp)
    80002ea4:	7a42                	ld	s4,48(sp)
    80002ea6:	7aa2                	ld	s5,40(sp)
    80002ea8:	7b02                	ld	s6,32(sp)
    80002eaa:	6be2                	ld	s7,24(sp)
    80002eac:	6c42                	ld	s8,16(sp)
    80002eae:	6ca2                	ld	s9,8(sp)
}
    80002eb0:	8526                	mv	a0,s1
    80002eb2:	60e6                	ld	ra,88(sp)
    80002eb4:	6446                	ld	s0,80(sp)
    80002eb6:	64a6                	ld	s1,72(sp)
    80002eb8:	6125                	addi	sp,sp,96
    80002eba:	8082                	ret
    brelse(bp);
    80002ebc:	854a                	mv	a0,s2
    80002ebe:	e13ff0ef          	jal	80002cd0 <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80002ec2:	015c87bb          	addw	a5,s9,s5
    80002ec6:	00078a9b          	sext.w	s5,a5
    80002eca:	004b2703          	lw	a4,4(s6)
    80002ece:	04eaff63          	bgeu	s5,a4,80002f2c <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80002ed2:	41fad79b          	sraiw	a5,s5,0x1f
    80002ed6:	0137d79b          	srliw	a5,a5,0x13
    80002eda:	015787bb          	addw	a5,a5,s5
    80002ede:	40d7d79b          	sraiw	a5,a5,0xd
    80002ee2:	01cb2583          	lw	a1,28(s6)
    80002ee6:	9dbd                	addw	a1,a1,a5
    80002ee8:	855e                	mv	a0,s7
    80002eea:	cdfff0ef          	jal	80002bc8 <bread>
    80002eee:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002ef0:	004b2503          	lw	a0,4(s6)
    80002ef4:	000a849b          	sext.w	s1,s5
    80002ef8:	8762                	mv	a4,s8
    80002efa:	fca4f1e3          	bgeu	s1,a0,80002ebc <balloc+0x90>
      m = 1 << (bi % 8);
    80002efe:	00777693          	andi	a3,a4,7
    80002f02:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80002f06:	41f7579b          	sraiw	a5,a4,0x1f
    80002f0a:	01d7d79b          	srliw	a5,a5,0x1d
    80002f0e:	9fb9                	addw	a5,a5,a4
    80002f10:	4037d79b          	sraiw	a5,a5,0x3
    80002f14:	00f90633          	add	a2,s2,a5
    80002f18:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80002f1c:	00c6f5b3          	and	a1,a3,a2
    80002f20:	d5a1                	beqz	a1,80002e68 <balloc+0x3c>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002f22:	2705                	addiw	a4,a4,1
    80002f24:	2485                	addiw	s1,s1,1
    80002f26:	fd471ae3          	bne	a4,s4,80002efa <balloc+0xce>
    80002f2a:	bf49                	j	80002ebc <balloc+0x90>
    80002f2c:	6906                	ld	s2,64(sp)
    80002f2e:	79e2                	ld	s3,56(sp)
    80002f30:	7a42                	ld	s4,48(sp)
    80002f32:	7aa2                	ld	s5,40(sp)
    80002f34:	7b02                	ld	s6,32(sp)
    80002f36:	6be2                	ld	s7,24(sp)
    80002f38:	6c42                	ld	s8,16(sp)
    80002f3a:	6ca2                	ld	s9,8(sp)
  printk("balloc: out of blocks\n");
    80002f3c:	00004517          	auipc	a0,0x4
    80002f40:	58450513          	addi	a0,a0,1412 # 800074c0 <etext+0x4c0>
    80002f44:	dc6fd0ef          	jal	8000050a <printk>
  return 0;
    80002f48:	4481                	li	s1,0
    80002f4a:	b79d                	j	80002eb0 <balloc+0x84>

0000000080002f4c <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002f4c:	7179                	addi	sp,sp,-48
    80002f4e:	f406                	sd	ra,40(sp)
    80002f50:	f022                	sd	s0,32(sp)
    80002f52:	ec26                	sd	s1,24(sp)
    80002f54:	e84a                	sd	s2,16(sp)
    80002f56:	e44e                	sd	s3,8(sp)
    80002f58:	1800                	addi	s0,sp,48
    80002f5a:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    80002f5c:	47ad                	li	a5,11
    80002f5e:	02b7e663          	bltu	a5,a1,80002f8a <bmap+0x3e>
    if ((addr = ip->addrs[bn]) == 0) {
    80002f62:	02059793          	slli	a5,a1,0x20
    80002f66:	01e7d593          	srli	a1,a5,0x1e
    80002f6a:	00b504b3          	add	s1,a0,a1
    80002f6e:	0504a903          	lw	s2,80(s1)
    80002f72:	06091a63          	bnez	s2,80002fe6 <bmap+0x9a>
      addr = balloc(ip->dev);
    80002f76:	4108                	lw	a0,0(a0)
    80002f78:	eb5ff0ef          	jal	80002e2c <balloc>
    80002f7c:	0005091b          	sext.w	s2,a0
      if (addr == 0)
    80002f80:	06090363          	beqz	s2,80002fe6 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    80002f84:	0524a823          	sw	s2,80(s1)
    80002f88:	a8b9                	j	80002fe6 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80002f8a:	ff45849b          	addiw	s1,a1,-12
    80002f8e:	0004871b          	sext.w	a4,s1

  if (bn < NINDIRECT) {
    80002f92:	0ff00793          	li	a5,255
    80002f96:	06e7ee63          	bltu	a5,a4,80003012 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80002f9a:	08052903          	lw	s2,128(a0)
    80002f9e:	00091d63          	bnez	s2,80002fb8 <bmap+0x6c>
      addr = balloc(ip->dev);
    80002fa2:	4108                	lw	a0,0(a0)
    80002fa4:	e89ff0ef          	jal	80002e2c <balloc>
    80002fa8:	0005091b          	sext.w	s2,a0
      if (addr == 0)
    80002fac:	02090d63          	beqz	s2,80002fe6 <bmap+0x9a>
    80002fb0:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002fb2:	0929a023          	sw	s2,128(s3)
    80002fb6:	a011                	j	80002fba <bmap+0x6e>
    80002fb8:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80002fba:	85ca                	mv	a1,s2
    80002fbc:	0009a503          	lw	a0,0(s3)
    80002fc0:	c09ff0ef          	jal	80002bc8 <bread>
    80002fc4:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    80002fc6:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    80002fca:	02049713          	slli	a4,s1,0x20
    80002fce:	01e75593          	srli	a1,a4,0x1e
    80002fd2:	00b784b3          	add	s1,a5,a1
    80002fd6:	0004a903          	lw	s2,0(s1)
    80002fda:	00090e63          	beqz	s2,80002ff6 <bmap+0xaa>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80002fde:	8552                	mv	a0,s4
    80002fe0:	cf1ff0ef          	jal	80002cd0 <brelse>
    return addr;
    80002fe4:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80002fe6:	854a                	mv	a0,s2
    80002fe8:	70a2                	ld	ra,40(sp)
    80002fea:	7402                	ld	s0,32(sp)
    80002fec:	64e2                	ld	s1,24(sp)
    80002fee:	6942                	ld	s2,16(sp)
    80002ff0:	69a2                	ld	s3,8(sp)
    80002ff2:	6145                	addi	sp,sp,48
    80002ff4:	8082                	ret
      addr = balloc(ip->dev);
    80002ff6:	0009a503          	lw	a0,0(s3)
    80002ffa:	e33ff0ef          	jal	80002e2c <balloc>
    80002ffe:	0005091b          	sext.w	s2,a0
      if (addr) {
    80003002:	fc090ee3          	beqz	s2,80002fde <bmap+0x92>
        a[bn] = addr;
    80003006:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    8000300a:	8552                	mv	a0,s4
    8000300c:	679000ef          	jal	80003e84 <log_write>
    80003010:	b7f9                	j	80002fde <bmap+0x92>
    80003012:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003014:	00004517          	auipc	a0,0x4
    80003018:	4c450513          	addi	a0,a0,1220 # 800074d8 <etext+0x4d8>
    8000301c:	fd4fd0ef          	jal	800007f0 <panic>

0000000080003020 <iget>:
{
    80003020:	7179                	addi	sp,sp,-48
    80003022:	f406                	sd	ra,40(sp)
    80003024:	f022                	sd	s0,32(sp)
    80003026:	ec26                	sd	s1,24(sp)
    80003028:	e84a                	sd	s2,16(sp)
    8000302a:	e44e                	sd	s3,8(sp)
    8000302c:	e052                	sd	s4,0(sp)
    8000302e:	1800                	addi	s0,sp,48
    80003030:	89aa                	mv	s3,a0
    80003032:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003034:	0001e517          	auipc	a0,0x1e
    80003038:	9ac50513          	addi	a0,a0,-1620 # 800209e0 <itable>
    8000303c:	b95fd0ef          	jal	80000bd0 <acquire>
  empty = 0;
    80003040:	4901                	li	s2,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003042:	0001e497          	auipc	s1,0x1e
    80003046:	9b648493          	addi	s1,s1,-1610 # 800209f8 <itable+0x18>
    8000304a:	0001f697          	auipc	a3,0x1f
    8000304e:	43e68693          	addi	a3,a3,1086 # 80022488 <log>
    80003052:	a039                	j	80003060 <iget+0x40>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003054:	02090963          	beqz	s2,80003086 <iget+0x66>
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80003058:	08848493          	addi	s1,s1,136
    8000305c:	02d48863          	beq	s1,a3,8000308c <iget+0x6c>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80003060:	449c                	lw	a5,8(s1)
    80003062:	fef059e3          	blez	a5,80003054 <iget+0x34>
    80003066:	4098                	lw	a4,0(s1)
    80003068:	ff3716e3          	bne	a4,s3,80003054 <iget+0x34>
    8000306c:	40d8                	lw	a4,4(s1)
    8000306e:	ff4713e3          	bne	a4,s4,80003054 <iget+0x34>
      ip->ref++;
    80003072:	2785                	addiw	a5,a5,1
    80003074:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003076:	0001e517          	auipc	a0,0x1e
    8000307a:	96a50513          	addi	a0,a0,-1686 # 800209e0 <itable>
    8000307e:	bdffd0ef          	jal	80000c5c <release>
      return ip;
    80003082:	8926                	mv	s2,s1
    80003084:	a02d                	j	800030ae <iget+0x8e>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    80003086:	fbe9                	bnez	a5,80003058 <iget+0x38>
      empty = ip;
    80003088:	8926                	mv	s2,s1
    8000308a:	b7f9                	j	80003058 <iget+0x38>
  if (empty == 0)
    8000308c:	02090a63          	beqz	s2,800030c0 <iget+0xa0>
  ip->dev = dev;
    80003090:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003094:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80003098:	4785                	li	a5,1
    8000309a:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    8000309e:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    800030a2:	0001e517          	auipc	a0,0x1e
    800030a6:	93e50513          	addi	a0,a0,-1730 # 800209e0 <itable>
    800030aa:	bb3fd0ef          	jal	80000c5c <release>
}
    800030ae:	854a                	mv	a0,s2
    800030b0:	70a2                	ld	ra,40(sp)
    800030b2:	7402                	ld	s0,32(sp)
    800030b4:	64e2                	ld	s1,24(sp)
    800030b6:	6942                	ld	s2,16(sp)
    800030b8:	69a2                	ld	s3,8(sp)
    800030ba:	6a02                	ld	s4,0(sp)
    800030bc:	6145                	addi	sp,sp,48
    800030be:	8082                	ret
    panic("iget: no inodes");
    800030c0:	00004517          	auipc	a0,0x4
    800030c4:	43050513          	addi	a0,a0,1072 # 800074f0 <etext+0x4f0>
    800030c8:	f28fd0ef          	jal	800007f0 <panic>

00000000800030cc <iinit>:
{
    800030cc:	7179                	addi	sp,sp,-48
    800030ce:	f406                	sd	ra,40(sp)
    800030d0:	f022                	sd	s0,32(sp)
    800030d2:	ec26                	sd	s1,24(sp)
    800030d4:	e84a                	sd	s2,16(sp)
    800030d6:	e44e                	sd	s3,8(sp)
    800030d8:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800030da:	00004597          	auipc	a1,0x4
    800030de:	42658593          	addi	a1,a1,1062 # 80007500 <etext+0x500>
    800030e2:	0001e517          	auipc	a0,0x1e
    800030e6:	8fe50513          	addi	a0,a0,-1794 # 800209e0 <itable>
    800030ea:	a71fd0ef          	jal	80000b5a <initlock>
  for (i = 0; i < NINODE; i++) {
    800030ee:	0001e497          	auipc	s1,0x1e
    800030f2:	91a48493          	addi	s1,s1,-1766 # 80020a08 <itable+0x28>
    800030f6:	0001f997          	auipc	s3,0x1f
    800030fa:	3a298993          	addi	s3,s3,930 # 80022498 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800030fe:	00004917          	auipc	s2,0x4
    80003102:	40a90913          	addi	s2,s2,1034 # 80007508 <etext+0x508>
    80003106:	85ca                	mv	a1,s2
    80003108:	8526                	mv	a0,s1
    8000310a:	6ad000ef          	jal	80003fb6 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    8000310e:	08848493          	addi	s1,s1,136
    80003112:	ff349ae3          	bne	s1,s3,80003106 <iinit+0x3a>
}
    80003116:	70a2                	ld	ra,40(sp)
    80003118:	7402                	ld	s0,32(sp)
    8000311a:	64e2                	ld	s1,24(sp)
    8000311c:	6942                	ld	s2,16(sp)
    8000311e:	69a2                	ld	s3,8(sp)
    80003120:	6145                	addi	sp,sp,48
    80003122:	8082                	ret

0000000080003124 <ialloc>:
{
    80003124:	7139                	addi	sp,sp,-64
    80003126:	fc06                	sd	ra,56(sp)
    80003128:	f822                	sd	s0,48(sp)
    8000312a:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000312c:	0001e717          	auipc	a4,0x1e
    80003130:	8a072703          	lw	a4,-1888(a4) # 800209cc <sb+0xc>
    80003134:	4785                	li	a5,1
    80003136:	06e7f063          	bgeu	a5,a4,80003196 <ialloc+0x72>
    8000313a:	f426                	sd	s1,40(sp)
    8000313c:	f04a                	sd	s2,32(sp)
    8000313e:	ec4e                	sd	s3,24(sp)
    80003140:	e852                	sd	s4,16(sp)
    80003142:	e456                	sd	s5,8(sp)
    80003144:	e05a                	sd	s6,0(sp)
    80003146:	8aaa                	mv	s5,a0
    80003148:	8b2e                	mv	s6,a1
    8000314a:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    8000314c:	0001ea17          	auipc	s4,0x1e
    80003150:	874a0a13          	addi	s4,s4,-1932 # 800209c0 <sb>
    80003154:	00495593          	srli	a1,s2,0x4
    80003158:	018a2783          	lw	a5,24(s4)
    8000315c:	9dbd                	addw	a1,a1,a5
    8000315e:	8556                	mv	a0,s5
    80003160:	a69ff0ef          	jal	80002bc8 <bread>
    80003164:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80003166:	05850993          	addi	s3,a0,88
    8000316a:	00f97793          	andi	a5,s2,15
    8000316e:	079a                	slli	a5,a5,0x6
    80003170:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    80003172:	00099783          	lh	a5,0(s3)
    80003176:	cb9d                	beqz	a5,800031ac <ialloc+0x88>
    brelse(bp);
    80003178:	b59ff0ef          	jal	80002cd0 <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000317c:	0905                	addi	s2,s2,1
    8000317e:	00ca2703          	lw	a4,12(s4)
    80003182:	0009079b          	sext.w	a5,s2
    80003186:	fce7e7e3          	bltu	a5,a4,80003154 <ialloc+0x30>
    8000318a:	74a2                	ld	s1,40(sp)
    8000318c:	7902                	ld	s2,32(sp)
    8000318e:	69e2                	ld	s3,24(sp)
    80003190:	6a42                	ld	s4,16(sp)
    80003192:	6aa2                	ld	s5,8(sp)
    80003194:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    80003196:	00004517          	auipc	a0,0x4
    8000319a:	37a50513          	addi	a0,a0,890 # 80007510 <etext+0x510>
    8000319e:	b6cfd0ef          	jal	8000050a <printk>
  return 0;
    800031a2:	4501                	li	a0,0
}
    800031a4:	70e2                	ld	ra,56(sp)
    800031a6:	7442                	ld	s0,48(sp)
    800031a8:	6121                	addi	sp,sp,64
    800031aa:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800031ac:	04000613          	li	a2,64
    800031b0:	4581                	li	a1,0
    800031b2:	854e                	mv	a0,s3
    800031b4:	ae1fd0ef          	jal	80000c94 <memset>
      dip->type = type;
    800031b8:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    800031bc:	8526                	mv	a0,s1
    800031be:	4c7000ef          	jal	80003e84 <log_write>
      brelse(bp);
    800031c2:	8526                	mv	a0,s1
    800031c4:	b0dff0ef          	jal	80002cd0 <brelse>
      return iget(dev, inum);
    800031c8:	0009059b          	sext.w	a1,s2
    800031cc:	8556                	mv	a0,s5
    800031ce:	e53ff0ef          	jal	80003020 <iget>
    800031d2:	74a2                	ld	s1,40(sp)
    800031d4:	7902                	ld	s2,32(sp)
    800031d6:	69e2                	ld	s3,24(sp)
    800031d8:	6a42                	ld	s4,16(sp)
    800031da:	6aa2                	ld	s5,8(sp)
    800031dc:	6b02                	ld	s6,0(sp)
    800031de:	b7d9                	j	800031a4 <ialloc+0x80>

00000000800031e0 <iupdate>:
{
    800031e0:	1101                	addi	sp,sp,-32
    800031e2:	ec06                	sd	ra,24(sp)
    800031e4:	e822                	sd	s0,16(sp)
    800031e6:	e426                	sd	s1,8(sp)
    800031e8:	e04a                	sd	s2,0(sp)
    800031ea:	1000                	addi	s0,sp,32
    800031ec:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800031ee:	415c                	lw	a5,4(a0)
    800031f0:	0047d79b          	srliw	a5,a5,0x4
    800031f4:	0001d597          	auipc	a1,0x1d
    800031f8:	7e45a583          	lw	a1,2020(a1) # 800209d8 <sb+0x18>
    800031fc:	9dbd                	addw	a1,a1,a5
    800031fe:	4108                	lw	a0,0(a0)
    80003200:	9c9ff0ef          	jal	80002bc8 <bread>
    80003204:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    80003206:	05850793          	addi	a5,a0,88
    8000320a:	40d8                	lw	a4,4(s1)
    8000320c:	8b3d                	andi	a4,a4,15
    8000320e:	071a                	slli	a4,a4,0x6
    80003210:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003212:	04449703          	lh	a4,68(s1)
    80003216:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    8000321a:	04649703          	lh	a4,70(s1)
    8000321e:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003222:	04849703          	lh	a4,72(s1)
    80003226:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    8000322a:	04a49703          	lh	a4,74(s1)
    8000322e:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003232:	44f8                	lw	a4,76(s1)
    80003234:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003236:	03400613          	li	a2,52
    8000323a:	05048593          	addi	a1,s1,80
    8000323e:	00c78513          	addi	a0,a5,12
    80003242:	aaffd0ef          	jal	80000cf0 <memmove>
  log_write(bp);
    80003246:	854a                	mv	a0,s2
    80003248:	43d000ef          	jal	80003e84 <log_write>
  brelse(bp);
    8000324c:	854a                	mv	a0,s2
    8000324e:	a83ff0ef          	jal	80002cd0 <brelse>
}
    80003252:	60e2                	ld	ra,24(sp)
    80003254:	6442                	ld	s0,16(sp)
    80003256:	64a2                	ld	s1,8(sp)
    80003258:	6902                	ld	s2,0(sp)
    8000325a:	6105                	addi	sp,sp,32
    8000325c:	8082                	ret

000000008000325e <idup>:
{
    8000325e:	1101                	addi	sp,sp,-32
    80003260:	ec06                	sd	ra,24(sp)
    80003262:	e822                	sd	s0,16(sp)
    80003264:	e426                	sd	s1,8(sp)
    80003266:	1000                	addi	s0,sp,32
    80003268:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000326a:	0001d517          	auipc	a0,0x1d
    8000326e:	77650513          	addi	a0,a0,1910 # 800209e0 <itable>
    80003272:	95ffd0ef          	jal	80000bd0 <acquire>
  ip->ref++;
    80003276:	449c                	lw	a5,8(s1)
    80003278:	2785                	addiw	a5,a5,1
    8000327a:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000327c:	0001d517          	auipc	a0,0x1d
    80003280:	76450513          	addi	a0,a0,1892 # 800209e0 <itable>
    80003284:	9d9fd0ef          	jal	80000c5c <release>
}
    80003288:	8526                	mv	a0,s1
    8000328a:	60e2                	ld	ra,24(sp)
    8000328c:	6442                	ld	s0,16(sp)
    8000328e:	64a2                	ld	s1,8(sp)
    80003290:	6105                	addi	sp,sp,32
    80003292:	8082                	ret

0000000080003294 <ilock>:
{
    80003294:	1101                	addi	sp,sp,-32
    80003296:	ec06                	sd	ra,24(sp)
    80003298:	e822                	sd	s0,16(sp)
    8000329a:	e426                	sd	s1,8(sp)
    8000329c:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    8000329e:	cd19                	beqz	a0,800032bc <ilock+0x28>
    800032a0:	84aa                	mv	s1,a0
    800032a2:	451c                	lw	a5,8(a0)
    800032a4:	00f05c63          	blez	a5,800032bc <ilock+0x28>
  acquiresleep(&ip->lock);
    800032a8:	0541                	addi	a0,a0,16
    800032aa:	543000ef          	jal	80003fec <acquiresleep>
  if (ip->valid == 0) {
    800032ae:	40bc                	lw	a5,64(s1)
    800032b0:	cf89                	beqz	a5,800032ca <ilock+0x36>
}
    800032b2:	60e2                	ld	ra,24(sp)
    800032b4:	6442                	ld	s0,16(sp)
    800032b6:	64a2                	ld	s1,8(sp)
    800032b8:	6105                	addi	sp,sp,32
    800032ba:	8082                	ret
    800032bc:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800032be:	00004517          	auipc	a0,0x4
    800032c2:	26a50513          	addi	a0,a0,618 # 80007528 <etext+0x528>
    800032c6:	d2afd0ef          	jal	800007f0 <panic>
    800032ca:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800032cc:	40dc                	lw	a5,4(s1)
    800032ce:	0047d79b          	srliw	a5,a5,0x4
    800032d2:	0001d597          	auipc	a1,0x1d
    800032d6:	7065a583          	lw	a1,1798(a1) # 800209d8 <sb+0x18>
    800032da:	9dbd                	addw	a1,a1,a5
    800032dc:	4088                	lw	a0,0(s1)
    800032de:	8ebff0ef          	jal	80002bc8 <bread>
    800032e2:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    800032e4:	05850593          	addi	a1,a0,88
    800032e8:	40dc                	lw	a5,4(s1)
    800032ea:	8bbd                	andi	a5,a5,15
    800032ec:	079a                	slli	a5,a5,0x6
    800032ee:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800032f0:	00059783          	lh	a5,0(a1)
    800032f4:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800032f8:	00259783          	lh	a5,2(a1)
    800032fc:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003300:	00459783          	lh	a5,4(a1)
    80003304:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003308:	00659783          	lh	a5,6(a1)
    8000330c:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003310:	459c                	lw	a5,8(a1)
    80003312:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003314:	03400613          	li	a2,52
    80003318:	05b1                	addi	a1,a1,12
    8000331a:	05048513          	addi	a0,s1,80
    8000331e:	9d3fd0ef          	jal	80000cf0 <memmove>
    brelse(bp);
    80003322:	854a                	mv	a0,s2
    80003324:	9adff0ef          	jal	80002cd0 <brelse>
    ip->valid = 1;
    80003328:	4785                	li	a5,1
    8000332a:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    8000332c:	04449783          	lh	a5,68(s1)
    80003330:	c399                	beqz	a5,80003336 <ilock+0xa2>
    80003332:	6902                	ld	s2,0(sp)
    80003334:	bfbd                	j	800032b2 <ilock+0x1e>
      panic("ilock: no type");
    80003336:	00004517          	auipc	a0,0x4
    8000333a:	1fa50513          	addi	a0,a0,506 # 80007530 <etext+0x530>
    8000333e:	cb2fd0ef          	jal	800007f0 <panic>

0000000080003342 <iunlock>:
{
    80003342:	1101                	addi	sp,sp,-32
    80003344:	ec06                	sd	ra,24(sp)
    80003346:	e822                	sd	s0,16(sp)
    80003348:	e426                	sd	s1,8(sp)
    8000334a:	e04a                	sd	s2,0(sp)
    8000334c:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000334e:	c505                	beqz	a0,80003376 <iunlock+0x34>
    80003350:	84aa                	mv	s1,a0
    80003352:	01050913          	addi	s2,a0,16
    80003356:	854a                	mv	a0,s2
    80003358:	521000ef          	jal	80004078 <holdingsleep>
    8000335c:	cd09                	beqz	a0,80003376 <iunlock+0x34>
    8000335e:	449c                	lw	a5,8(s1)
    80003360:	00f05b63          	blez	a5,80003376 <iunlock+0x34>
  releasesleep(&ip->lock);
    80003364:	854a                	mv	a0,s2
    80003366:	4db000ef          	jal	80004040 <releasesleep>
}
    8000336a:	60e2                	ld	ra,24(sp)
    8000336c:	6442                	ld	s0,16(sp)
    8000336e:	64a2                	ld	s1,8(sp)
    80003370:	6902                	ld	s2,0(sp)
    80003372:	6105                	addi	sp,sp,32
    80003374:	8082                	ret
    panic("iunlock");
    80003376:	00004517          	auipc	a0,0x4
    8000337a:	1ca50513          	addi	a0,a0,458 # 80007540 <etext+0x540>
    8000337e:	c72fd0ef          	jal	800007f0 <panic>

0000000080003382 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003382:	7179                	addi	sp,sp,-48
    80003384:	f406                	sd	ra,40(sp)
    80003386:	f022                	sd	s0,32(sp)
    80003388:	ec26                	sd	s1,24(sp)
    8000338a:	e84a                	sd	s2,16(sp)
    8000338c:	e44e                	sd	s3,8(sp)
    8000338e:	1800                	addi	s0,sp,48
    80003390:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80003392:	05050493          	addi	s1,a0,80
    80003396:	08050913          	addi	s2,a0,128
    8000339a:	a021                	j	800033a2 <itrunc+0x20>
    8000339c:	0491                	addi	s1,s1,4
    8000339e:	01248b63          	beq	s1,s2,800033b4 <itrunc+0x32>
    if (ip->addrs[i]) {
    800033a2:	408c                	lw	a1,0(s1)
    800033a4:	dde5                	beqz	a1,8000339c <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800033a6:	0009a503          	lw	a0,0(s3)
    800033aa:	a17ff0ef          	jal	80002dc0 <bfree>
      ip->addrs[i] = 0;
    800033ae:	0004a023          	sw	zero,0(s1)
    800033b2:	b7ed                	j	8000339c <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    800033b4:	0809a583          	lw	a1,128(s3)
    800033b8:	ed89                	bnez	a1,800033d2 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800033ba:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800033be:	854e                	mv	a0,s3
    800033c0:	e21ff0ef          	jal	800031e0 <iupdate>
}
    800033c4:	70a2                	ld	ra,40(sp)
    800033c6:	7402                	ld	s0,32(sp)
    800033c8:	64e2                	ld	s1,24(sp)
    800033ca:	6942                	ld	s2,16(sp)
    800033cc:	69a2                	ld	s3,8(sp)
    800033ce:	6145                	addi	sp,sp,48
    800033d0:	8082                	ret
    800033d2:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800033d4:	0009a503          	lw	a0,0(s3)
    800033d8:	ff0ff0ef          	jal	80002bc8 <bread>
    800033dc:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    800033de:	05850493          	addi	s1,a0,88
    800033e2:	45850913          	addi	s2,a0,1112
    800033e6:	a021                	j	800033ee <itrunc+0x6c>
    800033e8:	0491                	addi	s1,s1,4
    800033ea:	01248963          	beq	s1,s2,800033fc <itrunc+0x7a>
      if (a[j])
    800033ee:	408c                	lw	a1,0(s1)
    800033f0:	dde5                	beqz	a1,800033e8 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800033f2:	0009a503          	lw	a0,0(s3)
    800033f6:	9cbff0ef          	jal	80002dc0 <bfree>
    800033fa:	b7fd                	j	800033e8 <itrunc+0x66>
    brelse(bp);
    800033fc:	8552                	mv	a0,s4
    800033fe:	8d3ff0ef          	jal	80002cd0 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003402:	0809a583          	lw	a1,128(s3)
    80003406:	0009a503          	lw	a0,0(s3)
    8000340a:	9b7ff0ef          	jal	80002dc0 <bfree>
    ip->addrs[NDIRECT] = 0;
    8000340e:	0809a023          	sw	zero,128(s3)
    80003412:	6a02                	ld	s4,0(sp)
    80003414:	b75d                	j	800033ba <itrunc+0x38>

0000000080003416 <iput>:
{
    80003416:	7179                	addi	sp,sp,-48
    80003418:	f406                	sd	ra,40(sp)
    8000341a:	f022                	sd	s0,32(sp)
    8000341c:	ec26                	sd	s1,24(sp)
    8000341e:	1800                	addi	s0,sp,48
    80003420:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003422:	0001d517          	auipc	a0,0x1d
    80003426:	5be50513          	addi	a0,a0,1470 # 800209e0 <itable>
    8000342a:	fa6fd0ef          	jal	80000bd0 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    8000342e:	449c                	lw	a5,8(s1)
    80003430:	4705                	li	a4,1
    80003432:	00e78f63          	beq	a5,a4,80003450 <iput+0x3a>
  ip->ref--;
    80003436:	37fd                	addiw	a5,a5,-1
    80003438:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000343a:	0001d517          	auipc	a0,0x1d
    8000343e:	5a650513          	addi	a0,a0,1446 # 800209e0 <itable>
    80003442:	81bfd0ef          	jal	80000c5c <release>
}
    80003446:	70a2                	ld	ra,40(sp)
    80003448:	7402                	ld	s0,32(sp)
    8000344a:	64e2                	ld	s1,24(sp)
    8000344c:	6145                	addi	sp,sp,48
    8000344e:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80003450:	40b8                	lw	a4,64(s1)
    80003452:	d375                	beqz	a4,80003436 <iput+0x20>
    80003454:	e84a                	sd	s2,16(sp)
    80003456:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    80003458:	0004aa03          	lw	s4,0(s1)
    8000345c:	0044a903          	lw	s2,4(s1)
  if (last) {
    80003460:	04a49703          	lh	a4,74(s1)
    80003464:	ef35                	bnez	a4,800034e0 <iput+0xca>
    80003466:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    80003468:	01048993          	addi	s3,s1,16
    8000346c:	854e                	mv	a0,s3
    8000346e:	37f000ef          	jal	80003fec <acquiresleep>
    release(&itable.lock);
    80003472:	0001d517          	auipc	a0,0x1d
    80003476:	56e50513          	addi	a0,a0,1390 # 800209e0 <itable>
    8000347a:	fe2fd0ef          	jal	80000c5c <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    8000347e:	8526                	mv	a0,s1
    80003480:	f03ff0ef          	jal	80003382 <itrunc>
    ip->valid = 0;
    80003484:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003488:	854e                	mv	a0,s3
    8000348a:	3b7000ef          	jal	80004040 <releasesleep>
    acquire(&itable.lock);
    8000348e:	0001d517          	auipc	a0,0x1d
    80003492:	55250513          	addi	a0,a0,1362 # 800209e0 <itable>
    80003496:	f3afd0ef          	jal	80000bd0 <acquire>
  ip->ref--;
    8000349a:	449c                	lw	a5,8(s1)
    8000349c:	37fd                	addiw	a5,a5,-1
    8000349e:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800034a0:	0001d517          	auipc	a0,0x1d
    800034a4:	54050513          	addi	a0,a0,1344 # 800209e0 <itable>
    800034a8:	fb4fd0ef          	jal	80000c5c <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800034ac:	0049559b          	srliw	a1,s2,0x4
    800034b0:	0001d797          	auipc	a5,0x1d
    800034b4:	5287a783          	lw	a5,1320(a5) # 800209d8 <sb+0x18>
    800034b8:	9dbd                	addw	a1,a1,a5
    800034ba:	8552                	mv	a0,s4
    800034bc:	f0cff0ef          	jal	80002bc8 <bread>
    800034c0:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800034c2:	00f97913          	andi	s2,s2,15
  dip->type = 0;
    800034c6:	091a                	slli	s2,s2,0x6
    800034c8:	992a                	add	s2,s2,a0
    800034ca:	04091c23          	sh	zero,88(s2)
  log_write(bp);
    800034ce:	1b7000ef          	jal	80003e84 <log_write>
  brelse(bp);
    800034d2:	8526                	mv	a0,s1
    800034d4:	ffcff0ef          	jal	80002cd0 <brelse>
}
    800034d8:	6942                	ld	s2,16(sp)
    800034da:	69a2                	ld	s3,8(sp)
    800034dc:	6a02                	ld	s4,0(sp)
    800034de:	b7a5                	j	80003446 <iput+0x30>
    800034e0:	6942                	ld	s2,16(sp)
    800034e2:	6a02                	ld	s4,0(sp)
    800034e4:	bf89                	j	80003436 <iput+0x20>

00000000800034e6 <iunlockput>:
{
    800034e6:	1101                	addi	sp,sp,-32
    800034e8:	ec06                	sd	ra,24(sp)
    800034ea:	e822                	sd	s0,16(sp)
    800034ec:	e426                	sd	s1,8(sp)
    800034ee:	1000                	addi	s0,sp,32
    800034f0:	84aa                	mv	s1,a0
  iunlock(ip);
    800034f2:	e51ff0ef          	jal	80003342 <iunlock>
  iput(ip);
    800034f6:	8526                	mv	a0,s1
    800034f8:	f1fff0ef          	jal	80003416 <iput>
}
    800034fc:	60e2                	ld	ra,24(sp)
    800034fe:	6442                	ld	s0,16(sp)
    80003500:	64a2                	ld	s1,8(sp)
    80003502:	6105                	addi	sp,sp,32
    80003504:	8082                	ret

0000000080003506 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003506:	0001d717          	auipc	a4,0x1d
    8000350a:	4c672703          	lw	a4,1222(a4) # 800209cc <sb+0xc>
    8000350e:	4785                	li	a5,1
    80003510:	0ae7ff63          	bgeu	a5,a4,800035ce <ireclaim+0xc8>
{
    80003514:	7139                	addi	sp,sp,-64
    80003516:	fc06                	sd	ra,56(sp)
    80003518:	f822                	sd	s0,48(sp)
    8000351a:	f426                	sd	s1,40(sp)
    8000351c:	f04a                	sd	s2,32(sp)
    8000351e:	ec4e                	sd	s3,24(sp)
    80003520:	e852                	sd	s4,16(sp)
    80003522:	e456                	sd	s5,8(sp)
    80003524:	e05a                	sd	s6,0(sp)
    80003526:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003528:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000352a:	00050a1b          	sext.w	s4,a0
    8000352e:	0001da97          	auipc	s5,0x1d
    80003532:	492a8a93          	addi	s5,s5,1170 # 800209c0 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80003536:	00004b17          	auipc	s6,0x4
    8000353a:	012b0b13          	addi	s6,s6,18 # 80007548 <etext+0x548>
    8000353e:	a099                	j	80003584 <ireclaim+0x7e>
    80003540:	85ce                	mv	a1,s3
    80003542:	855a                	mv	a0,s6
    80003544:	fc7fc0ef          	jal	8000050a <printk>
      ip = iget(dev, inum);
    80003548:	85ce                	mv	a1,s3
    8000354a:	8552                	mv	a0,s4
    8000354c:	ad5ff0ef          	jal	80003020 <iget>
    80003550:	89aa                	mv	s3,a0
    brelse(bp);
    80003552:	854a                	mv	a0,s2
    80003554:	f7cff0ef          	jal	80002cd0 <brelse>
    if (ip) {
    80003558:	00098f63          	beqz	s3,80003576 <ireclaim+0x70>
      begin_op();
    8000355c:	782000ef          	jal	80003cde <begin_op>
      ilock(ip);
    80003560:	854e                	mv	a0,s3
    80003562:	d33ff0ef          	jal	80003294 <ilock>
      iunlock(ip);
    80003566:	854e                	mv	a0,s3
    80003568:	ddbff0ef          	jal	80003342 <iunlock>
      iput(ip);
    8000356c:	854e                	mv	a0,s3
    8000356e:	ea9ff0ef          	jal	80003416 <iput>
      end_op();
    80003572:	7f2000ef          	jal	80003d64 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003576:	0485                	addi	s1,s1,1
    80003578:	00caa703          	lw	a4,12(s5)
    8000357c:	0004879b          	sext.w	a5,s1
    80003580:	02e7fd63          	bgeu	a5,a4,800035ba <ireclaim+0xb4>
    80003584:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003588:	0044d593          	srli	a1,s1,0x4
    8000358c:	018aa783          	lw	a5,24(s5)
    80003590:	9dbd                	addw	a1,a1,a5
    80003592:	8552                	mv	a0,s4
    80003594:	e34ff0ef          	jal	80002bc8 <bread>
    80003598:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000359a:	05850793          	addi	a5,a0,88
    8000359e:	00f9f713          	andi	a4,s3,15
    800035a2:	071a                	slli	a4,a4,0x6
    800035a4:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    800035a6:	00079703          	lh	a4,0(a5)
    800035aa:	c701                	beqz	a4,800035b2 <ireclaim+0xac>
    800035ac:	00679783          	lh	a5,6(a5)
    800035b0:	dbc1                	beqz	a5,80003540 <ireclaim+0x3a>
    brelse(bp);
    800035b2:	854a                	mv	a0,s2
    800035b4:	f1cff0ef          	jal	80002cd0 <brelse>
    if (ip) {
    800035b8:	bf7d                	j	80003576 <ireclaim+0x70>
}
    800035ba:	70e2                	ld	ra,56(sp)
    800035bc:	7442                	ld	s0,48(sp)
    800035be:	74a2                	ld	s1,40(sp)
    800035c0:	7902                	ld	s2,32(sp)
    800035c2:	69e2                	ld	s3,24(sp)
    800035c4:	6a42                	ld	s4,16(sp)
    800035c6:	6aa2                	ld	s5,8(sp)
    800035c8:	6b02                	ld	s6,0(sp)
    800035ca:	6121                	addi	sp,sp,64
    800035cc:	8082                	ret
    800035ce:	8082                	ret

00000000800035d0 <fsinit>:
{
    800035d0:	7179                	addi	sp,sp,-48
    800035d2:	f406                	sd	ra,40(sp)
    800035d4:	f022                	sd	s0,32(sp)
    800035d6:	ec26                	sd	s1,24(sp)
    800035d8:	e84a                	sd	s2,16(sp)
    800035da:	e44e                	sd	s3,8(sp)
    800035dc:	1800                	addi	s0,sp,48
    800035de:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    800035e0:	4585                	li	a1,1
    800035e2:	de6ff0ef          	jal	80002bc8 <bread>
    800035e6:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    800035e8:	0001d997          	auipc	s3,0x1d
    800035ec:	3d898993          	addi	s3,s3,984 # 800209c0 <sb>
    800035f0:	02000613          	li	a2,32
    800035f4:	05850593          	addi	a1,a0,88
    800035f8:	854e                	mv	a0,s3
    800035fa:	ef6fd0ef          	jal	80000cf0 <memmove>
  brelse(bp);
    800035fe:	854a                	mv	a0,s2
    80003600:	ed0ff0ef          	jal	80002cd0 <brelse>
  if (sb.magic != FSMAGIC)
    80003604:	0009a703          	lw	a4,0(s3)
    80003608:	102037b7          	lui	a5,0x10203
    8000360c:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003610:	02f71363          	bne	a4,a5,80003636 <fsinit+0x66>
  initlog(dev, &sb);
    80003614:	0001d597          	auipc	a1,0x1d
    80003618:	3ac58593          	addi	a1,a1,940 # 800209c0 <sb>
    8000361c:	8526                	mv	a0,s1
    8000361e:	642000ef          	jal	80003c60 <initlog>
  ireclaim(dev);
    80003622:	8526                	mv	a0,s1
    80003624:	ee3ff0ef          	jal	80003506 <ireclaim>
}
    80003628:	70a2                	ld	ra,40(sp)
    8000362a:	7402                	ld	s0,32(sp)
    8000362c:	64e2                	ld	s1,24(sp)
    8000362e:	6942                	ld	s2,16(sp)
    80003630:	69a2                	ld	s3,8(sp)
    80003632:	6145                	addi	sp,sp,48
    80003634:	8082                	ret
    panic("invalid file system");
    80003636:	00004517          	auipc	a0,0x4
    8000363a:	f3250513          	addi	a0,a0,-206 # 80007568 <etext+0x568>
    8000363e:	9b2fd0ef          	jal	800007f0 <panic>

0000000080003642 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003642:	1141                	addi	sp,sp,-16
    80003644:	e422                	sd	s0,8(sp)
    80003646:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003648:	411c                	lw	a5,0(a0)
    8000364a:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    8000364c:	415c                	lw	a5,4(a0)
    8000364e:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003650:	04451783          	lh	a5,68(a0)
    80003654:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003658:	04a51783          	lh	a5,74(a0)
    8000365c:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003660:	04c56783          	lwu	a5,76(a0)
    80003664:	e99c                	sd	a5,16(a1)
}
    80003666:	6422                	ld	s0,8(sp)
    80003668:	0141                	addi	sp,sp,16
    8000366a:	8082                	ret

000000008000366c <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    8000366c:	457c                	lw	a5,76(a0)
    8000366e:	0ed7eb63          	bltu	a5,a3,80003764 <readi+0xf8>
{
    80003672:	7159                	addi	sp,sp,-112
    80003674:	f486                	sd	ra,104(sp)
    80003676:	f0a2                	sd	s0,96(sp)
    80003678:	eca6                	sd	s1,88(sp)
    8000367a:	e0d2                	sd	s4,64(sp)
    8000367c:	fc56                	sd	s5,56(sp)
    8000367e:	f85a                	sd	s6,48(sp)
    80003680:	f45e                	sd	s7,40(sp)
    80003682:	1880                	addi	s0,sp,112
    80003684:	8b2a                	mv	s6,a0
    80003686:	8bae                	mv	s7,a1
    80003688:	8a32                	mv	s4,a2
    8000368a:	84b6                	mv	s1,a3
    8000368c:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    8000368e:	9f35                	addw	a4,a4,a3
    return 0;
    80003690:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80003692:	0cd76063          	bltu	a4,a3,80003752 <readi+0xe6>
    80003696:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80003698:	00e7f463          	bgeu	a5,a4,800036a0 <readi+0x34>
    n = ip->size - off;
    8000369c:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800036a0:	080a8f63          	beqz	s5,8000373e <readi+0xd2>
    800036a4:	e8ca                	sd	s2,80(sp)
    800036a6:	f062                	sd	s8,32(sp)
    800036a8:	ec66                	sd	s9,24(sp)
    800036aa:	e86a                	sd	s10,16(sp)
    800036ac:	e46e                	sd	s11,8(sp)
    800036ae:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    800036b0:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800036b4:	5c7d                	li	s8,-1
    800036b6:	a80d                	j	800036e8 <readi+0x7c>
    800036b8:	020d1d93          	slli	s11,s10,0x20
    800036bc:	020ddd93          	srli	s11,s11,0x20
    800036c0:	05890613          	addi	a2,s2,88
    800036c4:	86ee                	mv	a3,s11
    800036c6:	963a                	add	a2,a2,a4
    800036c8:	85d2                	mv	a1,s4
    800036ca:	855e                	mv	a0,s7
    800036cc:	bbbfe0ef          	jal	80002286 <either_copyout>
    800036d0:	05850763          	beq	a0,s8,8000371e <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800036d4:	854a                	mv	a0,s2
    800036d6:	dfaff0ef          	jal	80002cd0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    800036da:	013d09bb          	addw	s3,s10,s3
    800036de:	009d04bb          	addw	s1,s10,s1
    800036e2:	9a6e                	add	s4,s4,s11
    800036e4:	0559f763          	bgeu	s3,s5,80003732 <readi+0xc6>
    uint addr = bmap(ip, off / BSIZE);
    800036e8:	00a4d59b          	srliw	a1,s1,0xa
    800036ec:	855a                	mv	a0,s6
    800036ee:	85fff0ef          	jal	80002f4c <bmap>
    800036f2:	0005059b          	sext.w	a1,a0
    if (addr == 0)
    800036f6:	c5b1                	beqz	a1,80003742 <readi+0xd6>
    bp = bread(ip->dev, addr);
    800036f8:	000b2503          	lw	a0,0(s6)
    800036fc:	cccff0ef          	jal	80002bc8 <bread>
    80003700:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003702:	3ff4f713          	andi	a4,s1,1023
    80003706:	40ec87bb          	subw	a5,s9,a4
    8000370a:	413a86bb          	subw	a3,s5,s3
    8000370e:	8d3e                	mv	s10,a5
    80003710:	2781                	sext.w	a5,a5
    80003712:	0006861b          	sext.w	a2,a3
    80003716:	faf671e3          	bgeu	a2,a5,800036b8 <readi+0x4c>
    8000371a:	8d36                	mv	s10,a3
    8000371c:	bf71                	j	800036b8 <readi+0x4c>
      brelse(bp);
    8000371e:	854a                	mv	a0,s2
    80003720:	db0ff0ef          	jal	80002cd0 <brelse>
      tot = -1;
    80003724:	59fd                	li	s3,-1
      break;
    80003726:	6946                	ld	s2,80(sp)
    80003728:	7c02                	ld	s8,32(sp)
    8000372a:	6ce2                	ld	s9,24(sp)
    8000372c:	6d42                	ld	s10,16(sp)
    8000372e:	6da2                	ld	s11,8(sp)
    80003730:	a831                	j	8000374c <readi+0xe0>
    80003732:	6946                	ld	s2,80(sp)
    80003734:	7c02                	ld	s8,32(sp)
    80003736:	6ce2                	ld	s9,24(sp)
    80003738:	6d42                	ld	s10,16(sp)
    8000373a:	6da2                	ld	s11,8(sp)
    8000373c:	a801                	j	8000374c <readi+0xe0>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    8000373e:	89d6                	mv	s3,s5
    80003740:	a031                	j	8000374c <readi+0xe0>
    80003742:	6946                	ld	s2,80(sp)
    80003744:	7c02                	ld	s8,32(sp)
    80003746:	6ce2                	ld	s9,24(sp)
    80003748:	6d42                	ld	s10,16(sp)
    8000374a:	6da2                	ld	s11,8(sp)
  }
  return tot;
    8000374c:	0009851b          	sext.w	a0,s3
    80003750:	69a6                	ld	s3,72(sp)
}
    80003752:	70a6                	ld	ra,104(sp)
    80003754:	7406                	ld	s0,96(sp)
    80003756:	64e6                	ld	s1,88(sp)
    80003758:	6a06                	ld	s4,64(sp)
    8000375a:	7ae2                	ld	s5,56(sp)
    8000375c:	7b42                	ld	s6,48(sp)
    8000375e:	7ba2                	ld	s7,40(sp)
    80003760:	6165                	addi	sp,sp,112
    80003762:	8082                	ret
    return 0;
    80003764:	4501                	li	a0,0
}
    80003766:	8082                	ret

0000000080003768 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80003768:	457c                	lw	a5,76(a0)
    8000376a:	10d7e363          	bltu	a5,a3,80003870 <writei+0x108>
{
    8000376e:	7159                	addi	sp,sp,-112
    80003770:	f486                	sd	ra,104(sp)
    80003772:	f0a2                	sd	s0,96(sp)
    80003774:	e8ca                	sd	s2,80(sp)
    80003776:	e0d2                	sd	s4,64(sp)
    80003778:	fc56                	sd	s5,56(sp)
    8000377a:	f85a                	sd	s6,48(sp)
    8000377c:	f45e                	sd	s7,40(sp)
    8000377e:	1880                	addi	s0,sp,112
    80003780:	8aaa                	mv	s5,a0
    80003782:	8bae                	mv	s7,a1
    80003784:	8a32                	mv	s4,a2
    80003786:	8936                	mv	s2,a3
    80003788:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    8000378a:	00e687bb          	addw	a5,a3,a4
    8000378e:	0ed7e363          	bltu	a5,a3,80003874 <writei+0x10c>
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80003792:	00043737          	lui	a4,0x43
    80003796:	0ef76163          	bltu	a4,a5,80003878 <writei+0x110>
    8000379a:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    8000379c:	0c0b0263          	beqz	s6,80003860 <writei+0xf8>
    800037a0:	eca6                	sd	s1,88(sp)
    800037a2:	f062                	sd	s8,32(sp)
    800037a4:	ec66                	sd	s9,24(sp)
    800037a6:	e86a                	sd	s10,16(sp)
    800037a8:	e46e                	sd	s11,8(sp)
    800037aa:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    800037ac:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800037b0:	5c7d                	li	s8,-1
    800037b2:	a825                	j	800037ea <writei+0x82>
    800037b4:	020d1d93          	slli	s11,s10,0x20
    800037b8:	020ddd93          	srli	s11,s11,0x20
    800037bc:	05848513          	addi	a0,s1,88
    800037c0:	86ee                	mv	a3,s11
    800037c2:	8652                	mv	a2,s4
    800037c4:	85de                	mv	a1,s7
    800037c6:	953a                	add	a0,a0,a4
    800037c8:	b0bfe0ef          	jal	800022d2 <either_copyin>
    800037cc:	05850a63          	beq	a0,s8,80003820 <writei+0xb8>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    800037d0:	8526                	mv	a0,s1
    800037d2:	6b2000ef          	jal	80003e84 <log_write>
    brelse(bp);
    800037d6:	8526                	mv	a0,s1
    800037d8:	cf8ff0ef          	jal	80002cd0 <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    800037dc:	013d09bb          	addw	s3,s10,s3
    800037e0:	012d093b          	addw	s2,s10,s2
    800037e4:	9a6e                	add	s4,s4,s11
    800037e6:	0569f363          	bgeu	s3,s6,8000382c <writei+0xc4>
    uint addr = bmap(ip, off / BSIZE);
    800037ea:	00a9559b          	srliw	a1,s2,0xa
    800037ee:	8556                	mv	a0,s5
    800037f0:	f5cff0ef          	jal	80002f4c <bmap>
    800037f4:	0005059b          	sext.w	a1,a0
    if (addr == 0)
    800037f8:	c995                	beqz	a1,8000382c <writei+0xc4>
    bp = bread(ip->dev, addr);
    800037fa:	000aa503          	lw	a0,0(s5)
    800037fe:	bcaff0ef          	jal	80002bc8 <bread>
    80003802:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80003804:	3ff97713          	andi	a4,s2,1023
    80003808:	40ec87bb          	subw	a5,s9,a4
    8000380c:	413b06bb          	subw	a3,s6,s3
    80003810:	8d3e                	mv	s10,a5
    80003812:	2781                	sext.w	a5,a5
    80003814:	0006861b          	sext.w	a2,a3
    80003818:	f8f67ee3          	bgeu	a2,a5,800037b4 <writei+0x4c>
    8000381c:	8d36                	mv	s10,a3
    8000381e:	bf59                	j	800037b4 <writei+0x4c>
      log_write(bp);
    80003820:	8526                	mv	a0,s1
    80003822:	662000ef          	jal	80003e84 <log_write>
      brelse(bp);
    80003826:	8526                	mv	a0,s1
    80003828:	ca8ff0ef          	jal	80002cd0 <brelse>
  }

  if (off > ip->size)
    8000382c:	04caa783          	lw	a5,76(s5)
    80003830:	0327fa63          	bgeu	a5,s2,80003864 <writei+0xfc>
    ip->size = off;
    80003834:	052aa623          	sw	s2,76(s5)
    80003838:	64e6                	ld	s1,88(sp)
    8000383a:	7c02                	ld	s8,32(sp)
    8000383c:	6ce2                	ld	s9,24(sp)
    8000383e:	6d42                	ld	s10,16(sp)
    80003840:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003842:	8556                	mv	a0,s5
    80003844:	99dff0ef          	jal	800031e0 <iupdate>

  return tot;
    80003848:	0009851b          	sext.w	a0,s3
    8000384c:	69a6                	ld	s3,72(sp)
}
    8000384e:	70a6                	ld	ra,104(sp)
    80003850:	7406                	ld	s0,96(sp)
    80003852:	6946                	ld	s2,80(sp)
    80003854:	6a06                	ld	s4,64(sp)
    80003856:	7ae2                	ld	s5,56(sp)
    80003858:	7b42                	ld	s6,48(sp)
    8000385a:	7ba2                	ld	s7,40(sp)
    8000385c:	6165                	addi	sp,sp,112
    8000385e:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80003860:	89da                	mv	s3,s6
    80003862:	b7c5                	j	80003842 <writei+0xda>
    80003864:	64e6                	ld	s1,88(sp)
    80003866:	7c02                	ld	s8,32(sp)
    80003868:	6ce2                	ld	s9,24(sp)
    8000386a:	6d42                	ld	s10,16(sp)
    8000386c:	6da2                	ld	s11,8(sp)
    8000386e:	bfd1                	j	80003842 <writei+0xda>
    return -1;
    80003870:	557d                	li	a0,-1
}
    80003872:	8082                	ret
    return -1;
    80003874:	557d                	li	a0,-1
    80003876:	bfe1                	j	8000384e <writei+0xe6>
    return -1;
    80003878:	557d                	li	a0,-1
    8000387a:	bfd1                	j	8000384e <writei+0xe6>

000000008000387c <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    8000387c:	1141                	addi	sp,sp,-16
    8000387e:	e406                	sd	ra,8(sp)
    80003880:	e022                	sd	s0,0(sp)
    80003882:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003884:	4639                	li	a2,14
    80003886:	cdafd0ef          	jal	80000d60 <strncmp>
}
    8000388a:	60a2                	ld	ra,8(sp)
    8000388c:	6402                	ld	s0,0(sp)
    8000388e:	0141                	addi	sp,sp,16
    80003890:	8082                	ret

0000000080003892 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003892:	7139                	addi	sp,sp,-64
    80003894:	fc06                	sd	ra,56(sp)
    80003896:	f822                	sd	s0,48(sp)
    80003898:	f426                	sd	s1,40(sp)
    8000389a:	f04a                	sd	s2,32(sp)
    8000389c:	ec4e                	sd	s3,24(sp)
    8000389e:	e852                	sd	s4,16(sp)
    800038a0:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    800038a2:	04451703          	lh	a4,68(a0)
    800038a6:	4785                	li	a5,1
    800038a8:	00f71a63          	bne	a4,a5,800038bc <dirlookup+0x2a>
    800038ac:	892a                	mv	s2,a0
    800038ae:	89ae                	mv	s3,a1
    800038b0:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    800038b2:	457c                	lw	a5,76(a0)
    800038b4:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800038b6:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    800038b8:	e39d                	bnez	a5,800038de <dirlookup+0x4c>
    800038ba:	a095                	j	8000391e <dirlookup+0x8c>
    panic("dirlookup not DIR");
    800038bc:	00004517          	auipc	a0,0x4
    800038c0:	cc450513          	addi	a0,a0,-828 # 80007580 <etext+0x580>
    800038c4:	f2dfc0ef          	jal	800007f0 <panic>
      panic("dirlookup read");
    800038c8:	00004517          	auipc	a0,0x4
    800038cc:	cd050513          	addi	a0,a0,-816 # 80007598 <etext+0x598>
    800038d0:	f21fc0ef          	jal	800007f0 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    800038d4:	24c1                	addiw	s1,s1,16
    800038d6:	04c92783          	lw	a5,76(s2)
    800038da:	04f4f163          	bgeu	s1,a5,8000391c <dirlookup+0x8a>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800038de:	4741                	li	a4,16
    800038e0:	86a6                	mv	a3,s1
    800038e2:	fc040613          	addi	a2,s0,-64
    800038e6:	4581                	li	a1,0
    800038e8:	854a                	mv	a0,s2
    800038ea:	d83ff0ef          	jal	8000366c <readi>
    800038ee:	47c1                	li	a5,16
    800038f0:	fcf51ce3          	bne	a0,a5,800038c8 <dirlookup+0x36>
    if (de.inum == 0)
    800038f4:	fc045783          	lhu	a5,-64(s0)
    800038f8:	dff1                	beqz	a5,800038d4 <dirlookup+0x42>
    if (namecmp(name, de.name) == 0) {
    800038fa:	fc240593          	addi	a1,s0,-62
    800038fe:	854e                	mv	a0,s3
    80003900:	f7dff0ef          	jal	8000387c <namecmp>
    80003904:	f961                	bnez	a0,800038d4 <dirlookup+0x42>
      if (poff)
    80003906:	000a0463          	beqz	s4,8000390e <dirlookup+0x7c>
        *poff = off;
    8000390a:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    8000390e:	fc045583          	lhu	a1,-64(s0)
    80003912:	00092503          	lw	a0,0(s2)
    80003916:	f0aff0ef          	jal	80003020 <iget>
    8000391a:	a011                	j	8000391e <dirlookup+0x8c>
  return 0;
    8000391c:	4501                	li	a0,0
}
    8000391e:	70e2                	ld	ra,56(sp)
    80003920:	7442                	ld	s0,48(sp)
    80003922:	74a2                	ld	s1,40(sp)
    80003924:	7902                	ld	s2,32(sp)
    80003926:	69e2                	ld	s3,24(sp)
    80003928:	6a42                	ld	s4,16(sp)
    8000392a:	6121                	addi	sp,sp,64
    8000392c:	8082                	ret

000000008000392e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    8000392e:	711d                	addi	sp,sp,-96
    80003930:	ec86                	sd	ra,88(sp)
    80003932:	e8a2                	sd	s0,80(sp)
    80003934:	e4a6                	sd	s1,72(sp)
    80003936:	e0ca                	sd	s2,64(sp)
    80003938:	fc4e                	sd	s3,56(sp)
    8000393a:	f852                	sd	s4,48(sp)
    8000393c:	f456                	sd	s5,40(sp)
    8000393e:	f05a                	sd	s6,32(sp)
    80003940:	ec5e                	sd	s7,24(sp)
    80003942:	e862                	sd	s8,16(sp)
    80003944:	e466                	sd	s9,8(sp)
    80003946:	1080                	addi	s0,sp,96
    80003948:	84aa                	mv	s1,a0
    8000394a:	8b2e                	mv	s6,a1
    8000394c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    8000394e:	00054703          	lbu	a4,0(a0)
    80003952:	02f00793          	li	a5,47
    80003956:	00f70e63          	beq	a4,a5,80003972 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    8000395a:	f89fd0ef          	jal	800018e2 <myproc>
    8000395e:	15053503          	ld	a0,336(a0)
    80003962:	8fdff0ef          	jal	8000325e <idup>
    80003966:	8a2a                	mv	s4,a0
  while (*path == '/')
    80003968:	02f00913          	li	s2,47
  if (len >= DIRSIZ)
    8000396c:	4c35                	li	s8,13

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    8000396e:	4b85                	li	s7,1
    80003970:	a075                	j	80003a1c <namex+0xee>
    ip = iget(ROOTDEV, ROOTINO);
    80003972:	4585                	li	a1,1
    80003974:	4505                	li	a0,1
    80003976:	eaaff0ef          	jal	80003020 <iget>
    8000397a:	8a2a                	mv	s4,a0
    8000397c:	b7f5                	j	80003968 <namex+0x3a>
      iunlockput(ip);
    8000397e:	8552                	mv	a0,s4
    80003980:	b67ff0ef          	jal	800034e6 <iunlockput>
      return 0;
    80003984:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80003986:	8552                	mv	a0,s4
    80003988:	60e6                	ld	ra,88(sp)
    8000398a:	6446                	ld	s0,80(sp)
    8000398c:	64a6                	ld	s1,72(sp)
    8000398e:	6906                	ld	s2,64(sp)
    80003990:	79e2                	ld	s3,56(sp)
    80003992:	7a42                	ld	s4,48(sp)
    80003994:	7aa2                	ld	s5,40(sp)
    80003996:	7b02                	ld	s6,32(sp)
    80003998:	6be2                	ld	s7,24(sp)
    8000399a:	6c42                	ld	s8,16(sp)
    8000399c:	6ca2                	ld	s9,8(sp)
    8000399e:	6125                	addi	sp,sp,96
    800039a0:	8082                	ret
      iunlockput(ip);
    800039a2:	8552                	mv	a0,s4
    800039a4:	b43ff0ef          	jal	800034e6 <iunlockput>
      return 0;
    800039a8:	4a01                	li	s4,0
    800039aa:	bff1                	j	80003986 <namex+0x58>
      iunlock(ip);
    800039ac:	8552                	mv	a0,s4
    800039ae:	995ff0ef          	jal	80003342 <iunlock>
      return ip;
    800039b2:	bfd1                	j	80003986 <namex+0x58>
      iunlockput(ip);
    800039b4:	8552                	mv	a0,s4
    800039b6:	b31ff0ef          	jal	800034e6 <iunlockput>
      return 0;
    800039ba:	8a4e                	mv	s4,s3
    800039bc:	b7e9                	j	80003986 <namex+0x58>
  len = path - s;
    800039be:	40998633          	sub	a2,s3,s1
    800039c2:	00060c9b          	sext.w	s9,a2
  if (len >= DIRSIZ)
    800039c6:	099c5363          	bge	s8,s9,80003a4c <namex+0x11e>
    memmove(name, s, DIRSIZ);
    800039ca:	4639                	li	a2,14
    800039cc:	85a6                	mv	a1,s1
    800039ce:	8556                	mv	a0,s5
    800039d0:	b20fd0ef          	jal	80000cf0 <memmove>
    800039d4:	84ce                	mv	s1,s3
  while (*path == '/')
    800039d6:	0004c783          	lbu	a5,0(s1)
    800039da:	09279363          	bne	a5,s2,80003a60 <namex+0x132>
    path++;
    800039de:	0485                	addi	s1,s1,1
  while (*path == '/')
    800039e0:	0004c783          	lbu	a5,0(s1)
    800039e4:	ff278de3          	beq	a5,s2,800039de <namex+0xb0>
    ilock(ip);
    800039e8:	8552                	mv	a0,s4
    800039ea:	8abff0ef          	jal	80003294 <ilock>
    if (ip->type != T_DIR) {
    800039ee:	044a1783          	lh	a5,68(s4)
    800039f2:	f97796e3          	bne	a5,s7,8000397e <namex+0x50>
    if (ip->nlink == 0) {
    800039f6:	04aa1783          	lh	a5,74(s4)
    800039fa:	d7c5                	beqz	a5,800039a2 <namex+0x74>
    if (nameiparent && *path == '\0') {
    800039fc:	000b0563          	beqz	s6,80003a06 <namex+0xd8>
    80003a00:	0004c783          	lbu	a5,0(s1)
    80003a04:	d7c5                	beqz	a5,800039ac <namex+0x7e>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80003a06:	4601                	li	a2,0
    80003a08:	85d6                	mv	a1,s5
    80003a0a:	8552                	mv	a0,s4
    80003a0c:	e87ff0ef          	jal	80003892 <dirlookup>
    80003a10:	89aa                	mv	s3,a0
    80003a12:	d14d                	beqz	a0,800039b4 <namex+0x86>
    iunlockput(ip);
    80003a14:	8552                	mv	a0,s4
    80003a16:	ad1ff0ef          	jal	800034e6 <iunlockput>
    ip = next;
    80003a1a:	8a4e                	mv	s4,s3
  while (*path == '/')
    80003a1c:	0004c783          	lbu	a5,0(s1)
    80003a20:	01279763          	bne	a5,s2,80003a2e <namex+0x100>
    path++;
    80003a24:	0485                	addi	s1,s1,1
  while (*path == '/')
    80003a26:	0004c783          	lbu	a5,0(s1)
    80003a2a:	ff278de3          	beq	a5,s2,80003a24 <namex+0xf6>
  if (*path == 0)
    80003a2e:	cb95                	beqz	a5,80003a62 <namex+0x134>
  while (*path != '/' && *path != 0)
    80003a30:	0004c783          	lbu	a5,0(s1)
    80003a34:	89a6                	mv	s3,s1
  len = path - s;
    80003a36:	4c81                	li	s9,0
    80003a38:	4601                	li	a2,0
  while (*path != '/' && *path != 0)
    80003a3a:	01278963          	beq	a5,s2,80003a4c <namex+0x11e>
    80003a3e:	d3c1                	beqz	a5,800039be <namex+0x90>
    path++;
    80003a40:	0985                	addi	s3,s3,1
  while (*path != '/' && *path != 0)
    80003a42:	0009c783          	lbu	a5,0(s3)
    80003a46:	ff279ce3          	bne	a5,s2,80003a3e <namex+0x110>
    80003a4a:	bf95                	j	800039be <namex+0x90>
    memmove(name, s, len);
    80003a4c:	2601                	sext.w	a2,a2
    80003a4e:	85a6                	mv	a1,s1
    80003a50:	8556                	mv	a0,s5
    80003a52:	a9efd0ef          	jal	80000cf0 <memmove>
    name[len] = 0;
    80003a56:	9cd6                	add	s9,s9,s5
    80003a58:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003a5c:	84ce                	mv	s1,s3
    80003a5e:	bfa5                	j	800039d6 <namex+0xa8>
  while ((path = skipelem(path, name)) != 0) {
    80003a60:	f4c1                	bnez	s1,800039e8 <namex+0xba>
  if (nameiparent) {
    80003a62:	f20b02e3          	beqz	s6,80003986 <namex+0x58>
    iput(ip);
    80003a66:	8552                	mv	a0,s4
    80003a68:	9afff0ef          	jal	80003416 <iput>
    return 0;
    80003a6c:	4a01                	li	s4,0
    80003a6e:	bf21                	j	80003986 <namex+0x58>

0000000080003a70 <dirlink>:
{
    80003a70:	7139                	addi	sp,sp,-64
    80003a72:	fc06                	sd	ra,56(sp)
    80003a74:	f822                	sd	s0,48(sp)
    80003a76:	f04a                	sd	s2,32(sp)
    80003a78:	ec4e                	sd	s3,24(sp)
    80003a7a:	e852                	sd	s4,16(sp)
    80003a7c:	0080                	addi	s0,sp,64
    80003a7e:	892a                	mv	s2,a0
    80003a80:	8a2e                	mv	s4,a1
    80003a82:	89b2                	mv	s3,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80003a84:	4601                	li	a2,0
    80003a86:	e0dff0ef          	jal	80003892 <dirlookup>
    80003a8a:	e535                	bnez	a0,80003af6 <dirlink+0x86>
    80003a8c:	f426                	sd	s1,40(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003a8e:	04c92483          	lw	s1,76(s2)
    80003a92:	c48d                	beqz	s1,80003abc <dirlink+0x4c>
    80003a94:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003a96:	4741                	li	a4,16
    80003a98:	86a6                	mv	a3,s1
    80003a9a:	fc040613          	addi	a2,s0,-64
    80003a9e:	4581                	li	a1,0
    80003aa0:	854a                	mv	a0,s2
    80003aa2:	bcbff0ef          	jal	8000366c <readi>
    80003aa6:	47c1                	li	a5,16
    80003aa8:	04f51b63          	bne	a0,a5,80003afe <dirlink+0x8e>
    if (de.inum == 0)
    80003aac:	fc045783          	lhu	a5,-64(s0)
    80003ab0:	c791                	beqz	a5,80003abc <dirlink+0x4c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80003ab2:	24c1                	addiw	s1,s1,16
    80003ab4:	04c92783          	lw	a5,76(s2)
    80003ab8:	fcf4efe3          	bltu	s1,a5,80003a96 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003abc:	4639                	li	a2,14
    80003abe:	85d2                	mv	a1,s4
    80003ac0:	fc240513          	addi	a0,s0,-62
    80003ac4:	ad2fd0ef          	jal	80000d96 <strncpy>
  de.inum = inum;
    80003ac8:	fd341023          	sh	s3,-64(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003acc:	4741                	li	a4,16
    80003ace:	86a6                	mv	a3,s1
    80003ad0:	fc040613          	addi	a2,s0,-64
    80003ad4:	4581                	li	a1,0
    80003ad6:	854a                	mv	a0,s2
    80003ad8:	c91ff0ef          	jal	80003768 <writei>
    80003adc:	1541                	addi	a0,a0,-16
    80003ade:	00a03533          	snez	a0,a0
    80003ae2:	40a00533          	neg	a0,a0
    80003ae6:	74a2                	ld	s1,40(sp)
}
    80003ae8:	70e2                	ld	ra,56(sp)
    80003aea:	7442                	ld	s0,48(sp)
    80003aec:	7902                	ld	s2,32(sp)
    80003aee:	69e2                	ld	s3,24(sp)
    80003af0:	6a42                	ld	s4,16(sp)
    80003af2:	6121                	addi	sp,sp,64
    80003af4:	8082                	ret
    iput(ip);
    80003af6:	921ff0ef          	jal	80003416 <iput>
    return -1;
    80003afa:	557d                	li	a0,-1
    80003afc:	b7f5                	j	80003ae8 <dirlink+0x78>
      panic("dirlink read");
    80003afe:	00004517          	auipc	a0,0x4
    80003b02:	aaa50513          	addi	a0,a0,-1366 # 800075a8 <etext+0x5a8>
    80003b06:	cebfc0ef          	jal	800007f0 <panic>

0000000080003b0a <namei>:

struct inode *
namei(char *path)
{
    80003b0a:	1101                	addi	sp,sp,-32
    80003b0c:	ec06                	sd	ra,24(sp)
    80003b0e:	e822                	sd	s0,16(sp)
    80003b10:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003b12:	fe040613          	addi	a2,s0,-32
    80003b16:	4581                	li	a1,0
    80003b18:	e17ff0ef          	jal	8000392e <namex>
}
    80003b1c:	60e2                	ld	ra,24(sp)
    80003b1e:	6442                	ld	s0,16(sp)
    80003b20:	6105                	addi	sp,sp,32
    80003b22:	8082                	ret

0000000080003b24 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003b24:	1141                	addi	sp,sp,-16
    80003b26:	e406                	sd	ra,8(sp)
    80003b28:	e022                	sd	s0,0(sp)
    80003b2a:	0800                	addi	s0,sp,16
    80003b2c:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003b2e:	4585                	li	a1,1
    80003b30:	dffff0ef          	jal	8000392e <namex>
}
    80003b34:	60a2                	ld	ra,8(sp)
    80003b36:	6402                	ld	s0,0(sp)
    80003b38:	0141                	addi	sp,sp,16
    80003b3a:	8082                	ret

0000000080003b3c <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003b3c:	1101                	addi	sp,sp,-32
    80003b3e:	ec06                	sd	ra,24(sp)
    80003b40:	e822                	sd	s0,16(sp)
    80003b42:	e426                	sd	s1,8(sp)
    80003b44:	e04a                	sd	s2,0(sp)
    80003b46:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003b48:	0001f917          	auipc	s2,0x1f
    80003b4c:	94090913          	addi	s2,s2,-1728 # 80022488 <log>
    80003b50:	01892583          	lw	a1,24(s2)
    80003b54:	02492503          	lw	a0,36(s2)
    80003b58:	870ff0ef          	jal	80002bc8 <bread>
    80003b5c:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80003b5e:	02c92603          	lw	a2,44(s2)
    80003b62:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003b64:	00c05f63          	blez	a2,80003b82 <write_head+0x46>
    80003b68:	0001f717          	auipc	a4,0x1f
    80003b6c:	95070713          	addi	a4,a4,-1712 # 800224b8 <log+0x30>
    80003b70:	87aa                	mv	a5,a0
    80003b72:	060a                	slli	a2,a2,0x2
    80003b74:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003b76:	4314                	lw	a3,0(a4)
    80003b78:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003b7a:	0711                	addi	a4,a4,4
    80003b7c:	0791                	addi	a5,a5,4
    80003b7e:	fec79ce3          	bne	a5,a2,80003b76 <write_head+0x3a>
  }
  bwrite(buf);
    80003b82:	8526                	mv	a0,s1
    80003b84:	91aff0ef          	jal	80002c9e <bwrite>
  brelse(buf);
    80003b88:	8526                	mv	a0,s1
    80003b8a:	946ff0ef          	jal	80002cd0 <brelse>
}
    80003b8e:	60e2                	ld	ra,24(sp)
    80003b90:	6442                	ld	s0,16(sp)
    80003b92:	64a2                	ld	s1,8(sp)
    80003b94:	6902                	ld	s2,0(sp)
    80003b96:	6105                	addi	sp,sp,32
    80003b98:	8082                	ret

0000000080003b9a <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003b9a:	0001f797          	auipc	a5,0x1f
    80003b9e:	91a7a783          	lw	a5,-1766(a5) # 800224b4 <log+0x2c>
    80003ba2:	0af05e63          	blez	a5,80003c5e <install_trans+0xc4>
{
    80003ba6:	715d                	addi	sp,sp,-80
    80003ba8:	e486                	sd	ra,72(sp)
    80003baa:	e0a2                	sd	s0,64(sp)
    80003bac:	fc26                	sd	s1,56(sp)
    80003bae:	f84a                	sd	s2,48(sp)
    80003bb0:	f44e                	sd	s3,40(sp)
    80003bb2:	f052                	sd	s4,32(sp)
    80003bb4:	ec56                	sd	s5,24(sp)
    80003bb6:	e85a                	sd	s6,16(sp)
    80003bb8:	e45e                	sd	s7,8(sp)
    80003bba:	0880                	addi	s0,sp,80
    80003bbc:	8b2a                	mv	s6,a0
    80003bbe:	0001fa97          	auipc	s5,0x1f
    80003bc2:	8faa8a93          	addi	s5,s5,-1798 # 800224b8 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003bc6:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003bc8:	00004b97          	auipc	s7,0x4
    80003bcc:	9f0b8b93          	addi	s7,s7,-1552 # 800075b8 <etext+0x5b8>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003bd0:	0001fa17          	auipc	s4,0x1f
    80003bd4:	8b8a0a13          	addi	s4,s4,-1864 # 80022488 <log>
    80003bd8:	a025                	j	80003c00 <install_trans+0x66>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003bda:	000aa603          	lw	a2,0(s5)
    80003bde:	85ce                	mv	a1,s3
    80003be0:	855e                	mv	a0,s7
    80003be2:	929fc0ef          	jal	8000050a <printk>
    80003be6:	a839                	j	80003c04 <install_trans+0x6a>
    brelse(lbuf);
    80003be8:	854a                	mv	a0,s2
    80003bea:	8e6ff0ef          	jal	80002cd0 <brelse>
    brelse(dbuf);
    80003bee:	8526                	mv	a0,s1
    80003bf0:	8e0ff0ef          	jal	80002cd0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003bf4:	2985                	addiw	s3,s3,1
    80003bf6:	0a91                	addi	s5,s5,4
    80003bf8:	02ca2783          	lw	a5,44(s4)
    80003bfc:	04f9d663          	bge	s3,a5,80003c48 <install_trans+0xae>
    if (recovering) {
    80003c00:	fc0b1de3          	bnez	s6,80003bda <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003c04:	018a2583          	lw	a1,24(s4)
    80003c08:	013585bb          	addw	a1,a1,s3
    80003c0c:	2585                	addiw	a1,a1,1
    80003c0e:	024a2503          	lw	a0,36(s4)
    80003c12:	fb7fe0ef          	jal	80002bc8 <bread>
    80003c16:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    80003c18:	000aa583          	lw	a1,0(s5)
    80003c1c:	024a2503          	lw	a0,36(s4)
    80003c20:	fa9fe0ef          	jal	80002bc8 <bread>
    80003c24:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003c26:	40000613          	li	a2,1024
    80003c2a:	05890593          	addi	a1,s2,88
    80003c2e:	05850513          	addi	a0,a0,88
    80003c32:	8befd0ef          	jal	80000cf0 <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003c36:	8526                	mv	a0,s1
    80003c38:	866ff0ef          	jal	80002c9e <bwrite>
    if (recovering == 0)
    80003c3c:	fa0b16e3          	bnez	s6,80003be8 <install_trans+0x4e>
      bunpin(dbuf);
    80003c40:	8526                	mv	a0,s1
    80003c42:	94aff0ef          	jal	80002d8c <bunpin>
    80003c46:	b74d                	j	80003be8 <install_trans+0x4e>
}
    80003c48:	60a6                	ld	ra,72(sp)
    80003c4a:	6406                	ld	s0,64(sp)
    80003c4c:	74e2                	ld	s1,56(sp)
    80003c4e:	7942                	ld	s2,48(sp)
    80003c50:	79a2                	ld	s3,40(sp)
    80003c52:	7a02                	ld	s4,32(sp)
    80003c54:	6ae2                	ld	s5,24(sp)
    80003c56:	6b42                	ld	s6,16(sp)
    80003c58:	6ba2                	ld	s7,8(sp)
    80003c5a:	6161                	addi	sp,sp,80
    80003c5c:	8082                	ret
    80003c5e:	8082                	ret

0000000080003c60 <initlog>:
{
    80003c60:	7179                	addi	sp,sp,-48
    80003c62:	f406                	sd	ra,40(sp)
    80003c64:	f022                	sd	s0,32(sp)
    80003c66:	ec26                	sd	s1,24(sp)
    80003c68:	e84a                	sd	s2,16(sp)
    80003c6a:	e44e                	sd	s3,8(sp)
    80003c6c:	1800                	addi	s0,sp,48
    80003c6e:	892a                	mv	s2,a0
    80003c70:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003c72:	0001f497          	auipc	s1,0x1f
    80003c76:	81648493          	addi	s1,s1,-2026 # 80022488 <log>
    80003c7a:	00004597          	auipc	a1,0x4
    80003c7e:	95e58593          	addi	a1,a1,-1698 # 800075d8 <etext+0x5d8>
    80003c82:	8526                	mv	a0,s1
    80003c84:	ed7fc0ef          	jal	80000b5a <initlock>
  log.start = sb->logstart;
    80003c88:	0149a583          	lw	a1,20(s3)
    80003c8c:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80003c8e:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003c92:	854a                	mv	a0,s2
    80003c94:	f35fe0ef          	jal	80002bc8 <bread>
  log.lh.n = lh->n;
    80003c98:	4d30                	lw	a2,88(a0)
    80003c9a:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003c9c:	00c05f63          	blez	a2,80003cba <initlog+0x5a>
    80003ca0:	87aa                	mv	a5,a0
    80003ca2:	0001f717          	auipc	a4,0x1f
    80003ca6:	81670713          	addi	a4,a4,-2026 # 800224b8 <log+0x30>
    80003caa:	060a                	slli	a2,a2,0x2
    80003cac:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003cae:	4ff4                	lw	a3,92(a5)
    80003cb0:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003cb2:	0791                	addi	a5,a5,4
    80003cb4:	0711                	addi	a4,a4,4
    80003cb6:	fec79ce3          	bne	a5,a2,80003cae <initlog+0x4e>
  brelse(buf);
    80003cba:	816ff0ef          	jal	80002cd0 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003cbe:	4505                	li	a0,1
    80003cc0:	edbff0ef          	jal	80003b9a <install_trans>
  log.lh.n = 0;
    80003cc4:	0001e797          	auipc	a5,0x1e
    80003cc8:	7e07a823          	sw	zero,2032(a5) # 800224b4 <log+0x2c>
  write_head(); // clear the log
    80003ccc:	e71ff0ef          	jal	80003b3c <write_head>
}
    80003cd0:	70a2                	ld	ra,40(sp)
    80003cd2:	7402                	ld	s0,32(sp)
    80003cd4:	64e2                	ld	s1,24(sp)
    80003cd6:	6942                	ld	s2,16(sp)
    80003cd8:	69a2                	ld	s3,8(sp)
    80003cda:	6145                	addi	sp,sp,48
    80003cdc:	8082                	ret

0000000080003cde <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003cde:	1101                	addi	sp,sp,-32
    80003ce0:	ec06                	sd	ra,24(sp)
    80003ce2:	e822                	sd	s0,16(sp)
    80003ce4:	e426                	sd	s1,8(sp)
    80003ce6:	e04a                	sd	s2,0(sp)
    80003ce8:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003cea:	0001e517          	auipc	a0,0x1e
    80003cee:	79e50513          	addi	a0,a0,1950 # 80022488 <log>
    80003cf2:	edffc0ef          	jal	80000bd0 <acquire>
  while (1) {
    if (log.committing) {
    80003cf6:	0001e497          	auipc	s1,0x1e
    80003cfa:	79248493          	addi	s1,s1,1938 # 80022488 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003cfe:	4979                	li	s2,30
    80003d00:	a821                	j	80003d18 <begin_op+0x3a>
      sleep_prepare(&log);
    80003d02:	8526                	mv	a0,s1
    80003d04:	9eefe0ef          	jal	80001ef2 <sleep_prepare>
      release(&log.lock);
    80003d08:	8526                	mv	a0,s1
    80003d0a:	f53fc0ef          	jal	80000c5c <release>
      sleep();
    80003d0e:	a20fe0ef          	jal	80001f2e <sleep>
      acquire(&log.lock);
    80003d12:	8526                	mv	a0,s1
    80003d14:	ebdfc0ef          	jal	80000bd0 <acquire>
    if (log.committing) {
    80003d18:	509c                	lw	a5,32(s1)
    80003d1a:	f7e5                	bnez	a5,80003d02 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003d1c:	4cd8                	lw	a4,28(s1)
    80003d1e:	2705                	addiw	a4,a4,1
    80003d20:	0027179b          	slliw	a5,a4,0x2
    80003d24:	9fb9                	addw	a5,a5,a4
    80003d26:	0017979b          	slliw	a5,a5,0x1
    80003d2a:	54d4                	lw	a3,44(s1)
    80003d2c:	9fb5                	addw	a5,a5,a3
    80003d2e:	00f95e63          	bge	s2,a5,80003d4a <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80003d32:	8526                	mv	a0,s1
    80003d34:	9befe0ef          	jal	80001ef2 <sleep_prepare>
      release(&log.lock);
    80003d38:	8526                	mv	a0,s1
    80003d3a:	f23fc0ef          	jal	80000c5c <release>
      sleep();
    80003d3e:	9f0fe0ef          	jal	80001f2e <sleep>
      acquire(&log.lock);
    80003d42:	8526                	mv	a0,s1
    80003d44:	e8dfc0ef          	jal	80000bd0 <acquire>
    80003d48:	bfc1                	j	80003d18 <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80003d4a:	0001e517          	auipc	a0,0x1e
    80003d4e:	73e50513          	addi	a0,a0,1854 # 80022488 <log>
    80003d52:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80003d54:	f09fc0ef          	jal	80000c5c <release>
      break;
    }
  }
}
    80003d58:	60e2                	ld	ra,24(sp)
    80003d5a:	6442                	ld	s0,16(sp)
    80003d5c:	64a2                	ld	s1,8(sp)
    80003d5e:	6902                	ld	s2,0(sp)
    80003d60:	6105                	addi	sp,sp,32
    80003d62:	8082                	ret

0000000080003d64 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003d64:	7139                	addi	sp,sp,-64
    80003d66:	fc06                	sd	ra,56(sp)
    80003d68:	f822                	sd	s0,48(sp)
    80003d6a:	f426                	sd	s1,40(sp)
    80003d6c:	f04a                	sd	s2,32(sp)
    80003d6e:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003d70:	0001e497          	auipc	s1,0x1e
    80003d74:	71848493          	addi	s1,s1,1816 # 80022488 <log>
    80003d78:	8526                	mv	a0,s1
    80003d7a:	e57fc0ef          	jal	80000bd0 <acquire>
  log.outstanding -= 1;
    80003d7e:	4cdc                	lw	a5,28(s1)
    80003d80:	37fd                	addiw	a5,a5,-1
    80003d82:	0007891b          	sext.w	s2,a5
    80003d86:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80003d88:	509c                	lw	a5,32(s1)
    80003d8a:	e3b1                	bnez	a5,80003dce <end_op+0x6a>
    panic("log.committing");
  if (log.outstanding == 0) {
    80003d8c:	04091a63          	bnez	s2,80003de0 <end_op+0x7c>
    do_commit = 1;
    log.committing = 1;
    80003d90:	0001e497          	auipc	s1,0x1e
    80003d94:	6f848493          	addi	s1,s1,1784 # 80022488 <log>
    80003d98:	4785                	li	a5,1
    80003d9a:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003d9c:	8526                	mv	a0,s1
    80003d9e:	ebffc0ef          	jal	80000c5c <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003da2:	54dc                	lw	a5,44(s1)
    80003da4:	04f04e63          	bgtz	a5,80003e00 <end_op+0x9c>
    acquire(&log.lock);
    80003da8:	0001e497          	auipc	s1,0x1e
    80003dac:	6e048493          	addi	s1,s1,1760 # 80022488 <log>
    80003db0:	8526                	mv	a0,s1
    80003db2:	e1ffc0ef          	jal	80000bd0 <acquire>
    log.committing = 0;
    80003db6:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80003dba:	549c                	lw	a5,40(s1)
    80003dbc:	2785                	addiw	a5,a5,1
    80003dbe:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    80003dc0:	8526                	mv	a0,s1
    80003dc2:	99cfe0ef          	jal	80001f5e <wakeup>
    release(&log.lock);
    80003dc6:	8526                	mv	a0,s1
    80003dc8:	e95fc0ef          	jal	80000c5c <release>
}
    80003dcc:	a025                	j	80003df4 <end_op+0x90>
    80003dce:	ec4e                	sd	s3,24(sp)
    80003dd0:	e852                	sd	s4,16(sp)
    80003dd2:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003dd4:	00004517          	auipc	a0,0x4
    80003dd8:	80c50513          	addi	a0,a0,-2036 # 800075e0 <etext+0x5e0>
    80003ddc:	a15fc0ef          	jal	800007f0 <panic>
    wakeup(&log);
    80003de0:	0001e497          	auipc	s1,0x1e
    80003de4:	6a848493          	addi	s1,s1,1704 # 80022488 <log>
    80003de8:	8526                	mv	a0,s1
    80003dea:	974fe0ef          	jal	80001f5e <wakeup>
  release(&log.lock);
    80003dee:	8526                	mv	a0,s1
    80003df0:	e6dfc0ef          	jal	80000c5c <release>
}
    80003df4:	70e2                	ld	ra,56(sp)
    80003df6:	7442                	ld	s0,48(sp)
    80003df8:	74a2                	ld	s1,40(sp)
    80003dfa:	7902                	ld	s2,32(sp)
    80003dfc:	6121                	addi	sp,sp,64
    80003dfe:	8082                	ret
    80003e00:	ec4e                	sd	s3,24(sp)
    80003e02:	e852                	sd	s4,16(sp)
    80003e04:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e06:	0001ea97          	auipc	s5,0x1e
    80003e0a:	6b2a8a93          	addi	s5,s5,1714 # 800224b8 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    80003e0e:	0001ea17          	auipc	s4,0x1e
    80003e12:	67aa0a13          	addi	s4,s4,1658 # 80022488 <log>
    80003e16:	018a2583          	lw	a1,24(s4)
    80003e1a:	012585bb          	addw	a1,a1,s2
    80003e1e:	2585                	addiw	a1,a1,1
    80003e20:	024a2503          	lw	a0,36(s4)
    80003e24:	da5fe0ef          	jal	80002bc8 <bread>
    80003e28:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003e2a:	000aa583          	lw	a1,0(s5)
    80003e2e:	024a2503          	lw	a0,36(s4)
    80003e32:	d97fe0ef          	jal	80002bc8 <bread>
    80003e36:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003e38:	40000613          	li	a2,1024
    80003e3c:	05850593          	addi	a1,a0,88
    80003e40:	05848513          	addi	a0,s1,88
    80003e44:	eadfc0ef          	jal	80000cf0 <memmove>
    bwrite(to); // write the log
    80003e48:	8526                	mv	a0,s1
    80003e4a:	e55fe0ef          	jal	80002c9e <bwrite>
    brelse(from);
    80003e4e:	854e                	mv	a0,s3
    80003e50:	e81fe0ef          	jal	80002cd0 <brelse>
    brelse(to);
    80003e54:	8526                	mv	a0,s1
    80003e56:	e7bfe0ef          	jal	80002cd0 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e5a:	2905                	addiw	s2,s2,1
    80003e5c:	0a91                	addi	s5,s5,4
    80003e5e:	02ca2783          	lw	a5,44(s4)
    80003e62:	faf94ae3          	blt	s2,a5,80003e16 <end_op+0xb2>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80003e66:	cd7ff0ef          	jal	80003b3c <write_head>
    install_trans(0); // Now install writes to home locations
    80003e6a:	4501                	li	a0,0
    80003e6c:	d2fff0ef          	jal	80003b9a <install_trans>
    log.lh.n = 0;
    80003e70:	0001e797          	auipc	a5,0x1e
    80003e74:	6407a223          	sw	zero,1604(a5) # 800224b4 <log+0x2c>
    write_head(); // Erase the transaction from the log
    80003e78:	cc5ff0ef          	jal	80003b3c <write_head>
    80003e7c:	69e2                	ld	s3,24(sp)
    80003e7e:	6a42                	ld	s4,16(sp)
    80003e80:	6aa2                	ld	s5,8(sp)
    80003e82:	b71d                	j	80003da8 <end_op+0x44>

0000000080003e84 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003e84:	1101                	addi	sp,sp,-32
    80003e86:	ec06                	sd	ra,24(sp)
    80003e88:	e822                	sd	s0,16(sp)
    80003e8a:	e426                	sd	s1,8(sp)
    80003e8c:	e04a                	sd	s2,0(sp)
    80003e8e:	1000                	addi	s0,sp,32
    80003e90:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003e92:	0001e917          	auipc	s2,0x1e
    80003e96:	5f690913          	addi	s2,s2,1526 # 80022488 <log>
    80003e9a:	854a                	mv	a0,s2
    80003e9c:	d35fc0ef          	jal	80000bd0 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003ea0:	02c92603          	lw	a2,44(s2)
    80003ea4:	47f5                	li	a5,29
    80003ea6:	04c7cc63          	blt	a5,a2,80003efe <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003eaa:	0001e797          	auipc	a5,0x1e
    80003eae:	5fa7a783          	lw	a5,1530(a5) # 800224a4 <log+0x1c>
    80003eb2:	04f05c63          	blez	a5,80003f0a <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003eb6:	4781                	li	a5,0
    80003eb8:	04c05f63          	blez	a2,80003f16 <log_write+0x92>
    if (log.lh.block[i] == b->blockno) // log absorption
    80003ebc:	44cc                	lw	a1,12(s1)
    80003ebe:	0001e717          	auipc	a4,0x1e
    80003ec2:	5fa70713          	addi	a4,a4,1530 # 800224b8 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80003ec6:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80003ec8:	4314                	lw	a3,0(a4)
    80003eca:	04b68663          	beq	a3,a1,80003f16 <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80003ece:	2785                	addiw	a5,a5,1
    80003ed0:	0711                	addi	a4,a4,4
    80003ed2:	fef61be3          	bne	a2,a5,80003ec8 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003ed6:	0621                	addi	a2,a2,8
    80003ed8:	060a                	slli	a2,a2,0x2
    80003eda:	0001e797          	auipc	a5,0x1e
    80003ede:	5ae78793          	addi	a5,a5,1454 # 80022488 <log>
    80003ee2:	97b2                	add	a5,a5,a2
    80003ee4:	44d8                	lw	a4,12(s1)
    80003ee6:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80003ee8:	8526                	mv	a0,s1
    80003eea:	e6ffe0ef          	jal	80002d58 <bpin>
    log.lh.n++;
    80003eee:	0001e717          	auipc	a4,0x1e
    80003ef2:	59a70713          	addi	a4,a4,1434 # 80022488 <log>
    80003ef6:	575c                	lw	a5,44(a4)
    80003ef8:	2785                	addiw	a5,a5,1
    80003efa:	d75c                	sw	a5,44(a4)
    80003efc:	a80d                	j	80003f2e <log_write+0xaa>
    panic("too big a transaction");
    80003efe:	00003517          	auipc	a0,0x3
    80003f02:	6f250513          	addi	a0,a0,1778 # 800075f0 <etext+0x5f0>
    80003f06:	8ebfc0ef          	jal	800007f0 <panic>
    panic("log_write outside of trans");
    80003f0a:	00003517          	auipc	a0,0x3
    80003f0e:	6fe50513          	addi	a0,a0,1790 # 80007608 <etext+0x608>
    80003f12:	8dffc0ef          	jal	800007f0 <panic>
  log.lh.block[i] = b->blockno;
    80003f16:	00878693          	addi	a3,a5,8
    80003f1a:	068a                	slli	a3,a3,0x2
    80003f1c:	0001e717          	auipc	a4,0x1e
    80003f20:	56c70713          	addi	a4,a4,1388 # 80022488 <log>
    80003f24:	9736                	add	a4,a4,a3
    80003f26:	44d4                	lw	a3,12(s1)
    80003f28:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80003f2a:	faf60fe3          	beq	a2,a5,80003ee8 <log_write+0x64>
  }
  release(&log.lock);
    80003f2e:	0001e517          	auipc	a0,0x1e
    80003f32:	55a50513          	addi	a0,a0,1370 # 80022488 <log>
    80003f36:	d27fc0ef          	jal	80000c5c <release>
}
    80003f3a:	60e2                	ld	ra,24(sp)
    80003f3c:	6442                	ld	s0,16(sp)
    80003f3e:	64a2                	ld	s1,8(sp)
    80003f40:	6902                	ld	s2,0(sp)
    80003f42:	6105                	addi	sp,sp,32
    80003f44:	8082                	ret

0000000080003f46 <sys_sync>:

uint64
sys_sync(void)
{
    80003f46:	1101                	addi	sp,sp,-32
    80003f48:	ec06                	sd	ra,24(sp)
    80003f4a:	e822                	sd	s0,16(sp)
    80003f4c:	e426                	sd	s1,8(sp)
    80003f4e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003f50:	0001e497          	auipc	s1,0x1e
    80003f54:	53848493          	addi	s1,s1,1336 # 80022488 <log>
    80003f58:	8526                	mv	a0,s1
    80003f5a:	c77fc0ef          	jal	80000bd0 <acquire>
  if (log.committing || log.outstanding > 0) {
    80003f5e:	509c                	lw	a5,32(s1)
    80003f60:	e799                	bnez	a5,80003f6e <sys_sync+0x28>
    80003f62:	0001e797          	auipc	a5,0x1e
    80003f66:	5427a783          	lw	a5,1346(a5) # 800224a4 <log+0x1c>
    80003f6a:	02f05a63          	blez	a5,80003f9e <sys_sync+0x58>
    80003f6e:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80003f70:	0001e917          	auipc	s2,0x1e
    80003f74:	54092903          	lw	s2,1344(s2) # 800224b0 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    80003f78:	0001e497          	auipc	s1,0x1e
    80003f7c:	51048493          	addi	s1,s1,1296 # 80022488 <log>
    80003f80:	8526                	mv	a0,s1
    80003f82:	f71fd0ef          	jal	80001ef2 <sleep_prepare>
      release(&log.lock);
    80003f86:	8526                	mv	a0,s1
    80003f88:	cd5fc0ef          	jal	80000c5c <release>
      sleep();
    80003f8c:	fa3fd0ef          	jal	80001f2e <sleep>
      acquire(&log.lock);
    80003f90:	8526                	mv	a0,s1
    80003f92:	c3ffc0ef          	jal	80000bd0 <acquire>
    while (log.ncommit < n) {
    80003f96:	549c                	lw	a5,40(s1)
    80003f98:	fef954e3          	bge	s2,a5,80003f80 <sys_sync+0x3a>
    80003f9c:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80003f9e:	0001e517          	auipc	a0,0x1e
    80003fa2:	4ea50513          	addi	a0,a0,1258 # 80022488 <log>
    80003fa6:	cb7fc0ef          	jal	80000c5c <release>
  return 0;
}
    80003faa:	4501                	li	a0,0
    80003fac:	60e2                	ld	ra,24(sp)
    80003fae:	6442                	ld	s0,16(sp)
    80003fb0:	64a2                	ld	s1,8(sp)
    80003fb2:	6105                	addi	sp,sp,32
    80003fb4:	8082                	ret

0000000080003fb6 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80003fb6:	1101                	addi	sp,sp,-32
    80003fb8:	ec06                	sd	ra,24(sp)
    80003fba:	e822                	sd	s0,16(sp)
    80003fbc:	e426                	sd	s1,8(sp)
    80003fbe:	e04a                	sd	s2,0(sp)
    80003fc0:	1000                	addi	s0,sp,32
    80003fc2:	84aa                	mv	s1,a0
    80003fc4:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80003fc6:	00003597          	auipc	a1,0x3
    80003fca:	66258593          	addi	a1,a1,1634 # 80007628 <etext+0x628>
    80003fce:	0521                	addi	a0,a0,8
    80003fd0:	b8bfc0ef          	jal	80000b5a <initlock>
  lk->name = name;
    80003fd4:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003fd8:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003fdc:	0204a423          	sw	zero,40(s1)
}
    80003fe0:	60e2                	ld	ra,24(sp)
    80003fe2:	6442                	ld	s0,16(sp)
    80003fe4:	64a2                	ld	s1,8(sp)
    80003fe6:	6902                	ld	s2,0(sp)
    80003fe8:	6105                	addi	sp,sp,32
    80003fea:	8082                	ret

0000000080003fec <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003fec:	1101                	addi	sp,sp,-32
    80003fee:	ec06                	sd	ra,24(sp)
    80003ff0:	e822                	sd	s0,16(sp)
    80003ff2:	e426                	sd	s1,8(sp)
    80003ff4:	e04a                	sd	s2,0(sp)
    80003ff6:	1000                	addi	s0,sp,32
    80003ff8:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003ffa:	00850913          	addi	s2,a0,8
    80003ffe:	854a                	mv	a0,s2
    80004000:	bd1fc0ef          	jal	80000bd0 <acquire>
  while (lk->locked) {
    80004004:	409c                	lw	a5,0(s1)
    80004006:	cf91                	beqz	a5,80004022 <acquiresleep+0x36>
    sleep_prepare(lk);
    80004008:	8526                	mv	a0,s1
    8000400a:	ee9fd0ef          	jal	80001ef2 <sleep_prepare>
    release(&lk->lk);
    8000400e:	854a                	mv	a0,s2
    80004010:	c4dfc0ef          	jal	80000c5c <release>
    sleep();
    80004014:	f1bfd0ef          	jal	80001f2e <sleep>
    acquire(&lk->lk);
    80004018:	854a                	mv	a0,s2
    8000401a:	bb7fc0ef          	jal	80000bd0 <acquire>
  while (lk->locked) {
    8000401e:	409c                	lw	a5,0(s1)
    80004020:	f7e5                	bnez	a5,80004008 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004022:	4785                	li	a5,1
    80004024:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004026:	8bdfd0ef          	jal	800018e2 <myproc>
    8000402a:	591c                	lw	a5,48(a0)
    8000402c:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    8000402e:	854a                	mv	a0,s2
    80004030:	c2dfc0ef          	jal	80000c5c <release>
}
    80004034:	60e2                	ld	ra,24(sp)
    80004036:	6442                	ld	s0,16(sp)
    80004038:	64a2                	ld	s1,8(sp)
    8000403a:	6902                	ld	s2,0(sp)
    8000403c:	6105                	addi	sp,sp,32
    8000403e:	8082                	ret

0000000080004040 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004040:	1101                	addi	sp,sp,-32
    80004042:	ec06                	sd	ra,24(sp)
    80004044:	e822                	sd	s0,16(sp)
    80004046:	e426                	sd	s1,8(sp)
    80004048:	e04a                	sd	s2,0(sp)
    8000404a:	1000                	addi	s0,sp,32
    8000404c:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000404e:	00850913          	addi	s2,a0,8
    80004052:	854a                	mv	a0,s2
    80004054:	b7dfc0ef          	jal	80000bd0 <acquire>
  lk->locked = 0;
    80004058:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000405c:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004060:	8526                	mv	a0,s1
    80004062:	efdfd0ef          	jal	80001f5e <wakeup>
  release(&lk->lk);
    80004066:	854a                	mv	a0,s2
    80004068:	bf5fc0ef          	jal	80000c5c <release>
}
    8000406c:	60e2                	ld	ra,24(sp)
    8000406e:	6442                	ld	s0,16(sp)
    80004070:	64a2                	ld	s1,8(sp)
    80004072:	6902                	ld	s2,0(sp)
    80004074:	6105                	addi	sp,sp,32
    80004076:	8082                	ret

0000000080004078 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004078:	7179                	addi	sp,sp,-48
    8000407a:	f406                	sd	ra,40(sp)
    8000407c:	f022                	sd	s0,32(sp)
    8000407e:	ec26                	sd	s1,24(sp)
    80004080:	e84a                	sd	s2,16(sp)
    80004082:	1800                	addi	s0,sp,48
    80004084:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    80004086:	00850913          	addi	s2,a0,8
    8000408a:	854a                	mv	a0,s2
    8000408c:	b45fc0ef          	jal	80000bd0 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004090:	409c                	lw	a5,0(s1)
    80004092:	ef81                	bnez	a5,800040aa <holdingsleep+0x32>
    80004094:	4481                	li	s1,0
  release(&lk->lk);
    80004096:	854a                	mv	a0,s2
    80004098:	bc5fc0ef          	jal	80000c5c <release>
  return r;
}
    8000409c:	8526                	mv	a0,s1
    8000409e:	70a2                	ld	ra,40(sp)
    800040a0:	7402                	ld	s0,32(sp)
    800040a2:	64e2                	ld	s1,24(sp)
    800040a4:	6942                	ld	s2,16(sp)
    800040a6:	6145                	addi	sp,sp,48
    800040a8:	8082                	ret
    800040aa:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800040ac:	0284a983          	lw	s3,40(s1)
    800040b0:	833fd0ef          	jal	800018e2 <myproc>
    800040b4:	5904                	lw	s1,48(a0)
    800040b6:	413484b3          	sub	s1,s1,s3
    800040ba:	0014b493          	seqz	s1,s1
    800040be:	69a2                	ld	s3,8(sp)
    800040c0:	bfd9                	j	80004096 <holdingsleep+0x1e>

00000000800040c2 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800040c2:	1141                	addi	sp,sp,-16
    800040c4:	e406                	sd	ra,8(sp)
    800040c6:	e022                	sd	s0,0(sp)
    800040c8:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800040ca:	00003597          	auipc	a1,0x3
    800040ce:	56e58593          	addi	a1,a1,1390 # 80007638 <etext+0x638>
    800040d2:	0001e517          	auipc	a0,0x1e
    800040d6:	4fe50513          	addi	a0,a0,1278 # 800225d0 <ftable>
    800040da:	a81fc0ef          	jal	80000b5a <initlock>
}
    800040de:	60a2                	ld	ra,8(sp)
    800040e0:	6402                	ld	s0,0(sp)
    800040e2:	0141                	addi	sp,sp,16
    800040e4:	8082                	ret

00000000800040e6 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    800040e6:	1101                	addi	sp,sp,-32
    800040e8:	ec06                	sd	ra,24(sp)
    800040ea:	e822                	sd	s0,16(sp)
    800040ec:	e426                	sd	s1,8(sp)
    800040ee:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800040f0:	0001e517          	auipc	a0,0x1e
    800040f4:	4e050513          	addi	a0,a0,1248 # 800225d0 <ftable>
    800040f8:	ad9fc0ef          	jal	80000bd0 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    800040fc:	0001e497          	auipc	s1,0x1e
    80004100:	4ec48493          	addi	s1,s1,1260 # 800225e8 <ftable+0x18>
    80004104:	0001f717          	auipc	a4,0x1f
    80004108:	48470713          	addi	a4,a4,1156 # 80023588 <disk>
    if (f->ref == 0) {
    8000410c:	40dc                	lw	a5,4(s1)
    8000410e:	cf89                	beqz	a5,80004128 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80004110:	02848493          	addi	s1,s1,40
    80004114:	fee49ce3          	bne	s1,a4,8000410c <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004118:	0001e517          	auipc	a0,0x1e
    8000411c:	4b850513          	addi	a0,a0,1208 # 800225d0 <ftable>
    80004120:	b3dfc0ef          	jal	80000c5c <release>
  return 0;
    80004124:	4481                	li	s1,0
    80004126:	a809                	j	80004138 <filealloc+0x52>
      f->ref = 1;
    80004128:	4785                	li	a5,1
    8000412a:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000412c:	0001e517          	auipc	a0,0x1e
    80004130:	4a450513          	addi	a0,a0,1188 # 800225d0 <ftable>
    80004134:	b29fc0ef          	jal	80000c5c <release>
}
    80004138:	8526                	mv	a0,s1
    8000413a:	60e2                	ld	ra,24(sp)
    8000413c:	6442                	ld	s0,16(sp)
    8000413e:	64a2                	ld	s1,8(sp)
    80004140:	6105                	addi	sp,sp,32
    80004142:	8082                	ret

0000000080004144 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    80004144:	1101                	addi	sp,sp,-32
    80004146:	ec06                	sd	ra,24(sp)
    80004148:	e822                	sd	s0,16(sp)
    8000414a:	e426                	sd	s1,8(sp)
    8000414c:	1000                	addi	s0,sp,32
    8000414e:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004150:	0001e517          	auipc	a0,0x1e
    80004154:	48050513          	addi	a0,a0,1152 # 800225d0 <ftable>
    80004158:	a79fc0ef          	jal	80000bd0 <acquire>
  if (f->ref < 1)
    8000415c:	40dc                	lw	a5,4(s1)
    8000415e:	02f05063          	blez	a5,8000417e <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80004162:	2785                	addiw	a5,a5,1
    80004164:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004166:	0001e517          	auipc	a0,0x1e
    8000416a:	46a50513          	addi	a0,a0,1130 # 800225d0 <ftable>
    8000416e:	aeffc0ef          	jal	80000c5c <release>
  return f;
}
    80004172:	8526                	mv	a0,s1
    80004174:	60e2                	ld	ra,24(sp)
    80004176:	6442                	ld	s0,16(sp)
    80004178:	64a2                	ld	s1,8(sp)
    8000417a:	6105                	addi	sp,sp,32
    8000417c:	8082                	ret
    panic("filedup");
    8000417e:	00003517          	auipc	a0,0x3
    80004182:	4c250513          	addi	a0,a0,1218 # 80007640 <etext+0x640>
    80004186:	e6afc0ef          	jal	800007f0 <panic>

000000008000418a <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000418a:	7139                	addi	sp,sp,-64
    8000418c:	fc06                	sd	ra,56(sp)
    8000418e:	f822                	sd	s0,48(sp)
    80004190:	f426                	sd	s1,40(sp)
    80004192:	0080                	addi	s0,sp,64
    80004194:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004196:	0001e517          	auipc	a0,0x1e
    8000419a:	43a50513          	addi	a0,a0,1082 # 800225d0 <ftable>
    8000419e:	a33fc0ef          	jal	80000bd0 <acquire>
  if (f->ref < 1)
    800041a2:	40dc                	lw	a5,4(s1)
    800041a4:	04f05a63          	blez	a5,800041f8 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    800041a8:	37fd                	addiw	a5,a5,-1
    800041aa:	0007871b          	sext.w	a4,a5
    800041ae:	c0dc                	sw	a5,4(s1)
    800041b0:	04e04e63          	bgtz	a4,8000420c <fileclose+0x82>
    800041b4:	f04a                	sd	s2,32(sp)
    800041b6:	ec4e                	sd	s3,24(sp)
    800041b8:	e852                	sd	s4,16(sp)
    800041ba:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800041bc:	0004a903          	lw	s2,0(s1)
    800041c0:	0094ca83          	lbu	s5,9(s1)
    800041c4:	0104ba03          	ld	s4,16(s1)
    800041c8:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    800041cc:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800041d0:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800041d4:	0001e517          	auipc	a0,0x1e
    800041d8:	3fc50513          	addi	a0,a0,1020 # 800225d0 <ftable>
    800041dc:	a81fc0ef          	jal	80000c5c <release>

  if (ff.type == FD_PIPE) {
    800041e0:	4785                	li	a5,1
    800041e2:	04f90063          	beq	s2,a5,80004222 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    800041e6:	3979                	addiw	s2,s2,-2
    800041e8:	4785                	li	a5,1
    800041ea:	0527f563          	bgeu	a5,s2,80004234 <fileclose+0xaa>
    800041ee:	7902                	ld	s2,32(sp)
    800041f0:	69e2                	ld	s3,24(sp)
    800041f2:	6a42                	ld	s4,16(sp)
    800041f4:	6aa2                	ld	s5,8(sp)
    800041f6:	a00d                	j	80004218 <fileclose+0x8e>
    800041f8:	f04a                	sd	s2,32(sp)
    800041fa:	ec4e                	sd	s3,24(sp)
    800041fc:	e852                	sd	s4,16(sp)
    800041fe:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004200:	00003517          	auipc	a0,0x3
    80004204:	44850513          	addi	a0,a0,1096 # 80007648 <etext+0x648>
    80004208:	de8fc0ef          	jal	800007f0 <panic>
    release(&ftable.lock);
    8000420c:	0001e517          	auipc	a0,0x1e
    80004210:	3c450513          	addi	a0,a0,964 # 800225d0 <ftable>
    80004214:	a49fc0ef          	jal	80000c5c <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004218:	70e2                	ld	ra,56(sp)
    8000421a:	7442                	ld	s0,48(sp)
    8000421c:	74a2                	ld	s1,40(sp)
    8000421e:	6121                	addi	sp,sp,64
    80004220:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004222:	85d6                	mv	a1,s5
    80004224:	8552                	mv	a0,s4
    80004226:	358000ef          	jal	8000457e <pipeclose>
    8000422a:	7902                	ld	s2,32(sp)
    8000422c:	69e2                	ld	s3,24(sp)
    8000422e:	6a42                	ld	s4,16(sp)
    80004230:	6aa2                	ld	s5,8(sp)
    80004232:	b7dd                	j	80004218 <fileclose+0x8e>
    begin_op();
    80004234:	aabff0ef          	jal	80003cde <begin_op>
    iput(ff.ip);
    80004238:	854e                	mv	a0,s3
    8000423a:	9dcff0ef          	jal	80003416 <iput>
    end_op();
    8000423e:	b27ff0ef          	jal	80003d64 <end_op>
    80004242:	7902                	ld	s2,32(sp)
    80004244:	69e2                	ld	s3,24(sp)
    80004246:	6a42                	ld	s4,16(sp)
    80004248:	6aa2                	ld	s5,8(sp)
    8000424a:	b7f9                	j	80004218 <fileclose+0x8e>

000000008000424c <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000424c:	715d                	addi	sp,sp,-80
    8000424e:	e486                	sd	ra,72(sp)
    80004250:	e0a2                	sd	s0,64(sp)
    80004252:	fc26                	sd	s1,56(sp)
    80004254:	f44e                	sd	s3,40(sp)
    80004256:	0880                	addi	s0,sp,80
    80004258:	84aa                	mv	s1,a0
    8000425a:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    8000425c:	e86fd0ef          	jal	800018e2 <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80004260:	409c                	lw	a5,0(s1)
    80004262:	37f9                	addiw	a5,a5,-2
    80004264:	4705                	li	a4,1
    80004266:	04f76863          	bltu	a4,a5,800042b6 <filestat+0x6a>
    8000426a:	f84a                	sd	s2,48(sp)
    8000426c:	892a                	mv	s2,a0
    memset(&st, 0, sizeof(st));
    8000426e:	4661                	li	a2,24
    80004270:	4581                	li	a1,0
    80004272:	fb840513          	addi	a0,s0,-72
    80004276:	a1ffc0ef          	jal	80000c94 <memset>
    ilock(f->ip);
    8000427a:	6c88                	ld	a0,24(s1)
    8000427c:	818ff0ef          	jal	80003294 <ilock>
    stati(f->ip, &st);
    80004280:	fb840593          	addi	a1,s0,-72
    80004284:	6c88                	ld	a0,24(s1)
    80004286:	bbcff0ef          	jal	80003642 <stati>
    iunlock(f->ip);
    8000428a:	6c88                	ld	a0,24(s1)
    8000428c:	8b6ff0ef          	jal	80003342 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    80004290:	4761                	li	a4,24
    80004292:	fb840693          	addi	a3,s0,-72
    80004296:	864e                	mv	a2,s3
    80004298:	04893583          	ld	a1,72(s2)
    8000429c:	05093503          	ld	a0,80(s2)
    800042a0:	a78fd0ef          	jal	80001518 <copyout>
    800042a4:	41f5551b          	sraiw	a0,a0,0x1f
    800042a8:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800042aa:	60a6                	ld	ra,72(sp)
    800042ac:	6406                	ld	s0,64(sp)
    800042ae:	74e2                	ld	s1,56(sp)
    800042b0:	79a2                	ld	s3,40(sp)
    800042b2:	6161                	addi	sp,sp,80
    800042b4:	8082                	ret
  return -1;
    800042b6:	557d                	li	a0,-1
    800042b8:	bfcd                	j	800042aa <filestat+0x5e>

00000000800042ba <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800042ba:	7179                	addi	sp,sp,-48
    800042bc:	f406                	sd	ra,40(sp)
    800042be:	f022                	sd	s0,32(sp)
    800042c0:	e84a                	sd	s2,16(sp)
    800042c2:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    800042c4:	00854783          	lbu	a5,8(a0)
    800042c8:	c3c5                	beqz	a5,80004368 <fileread+0xae>
    800042ca:	ec26                	sd	s1,24(sp)
    800042cc:	e44e                	sd	s3,8(sp)
    800042ce:	84aa                	mv	s1,a0
    800042d0:	89ae                	mv	s3,a1
    800042d2:	8932                	mv	s2,a2
    800042d4:	08064c63          	bltz	a2,8000436c <fileread+0xb2>
    return -1;

  if (f->type == FD_PIPE) {
    800042d8:	411c                	lw	a5,0(a0)
    800042da:	4705                	li	a4,1
    800042dc:	04e78363          	beq	a5,a4,80004322 <fileread+0x68>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800042e0:	470d                	li	a4,3
    800042e2:	04e78763          	beq	a5,a4,80004330 <fileread+0x76>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    800042e6:	4709                	li	a4,2
    800042e8:	06e79a63          	bne	a5,a4,8000435c <fileread+0xa2>
    ilock(f->ip);
    800042ec:	6d08                	ld	a0,24(a0)
    800042ee:	fa7fe0ef          	jal	80003294 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    800042f2:	874a                	mv	a4,s2
    800042f4:	5094                	lw	a3,32(s1)
    800042f6:	864e                	mv	a2,s3
    800042f8:	4585                	li	a1,1
    800042fa:	6c88                	ld	a0,24(s1)
    800042fc:	b70ff0ef          	jal	8000366c <readi>
    80004300:	892a                	mv	s2,a0
    80004302:	00a05563          	blez	a0,8000430c <fileread+0x52>
      f->off += r;
    80004306:	509c                	lw	a5,32(s1)
    80004308:	9fa9                	addw	a5,a5,a0
    8000430a:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000430c:	6c88                	ld	a0,24(s1)
    8000430e:	834ff0ef          	jal	80003342 <iunlock>
    80004312:	64e2                	ld	s1,24(sp)
    80004314:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004316:	854a                	mv	a0,s2
    80004318:	70a2                	ld	ra,40(sp)
    8000431a:	7402                	ld	s0,32(sp)
    8000431c:	6942                	ld	s2,16(sp)
    8000431e:	6145                	addi	sp,sp,48
    80004320:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004322:	6908                	ld	a0,16(a0)
    80004324:	3b6000ef          	jal	800046da <piperead>
    80004328:	892a                	mv	s2,a0
    8000432a:	64e2                	ld	s1,24(sp)
    8000432c:	69a2                	ld	s3,8(sp)
    8000432e:	b7e5                	j	80004316 <fileread+0x5c>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004330:	02451783          	lh	a5,36(a0)
    80004334:	03079693          	slli	a3,a5,0x30
    80004338:	92c1                	srli	a3,a3,0x30
    8000433a:	4725                	li	a4,9
    8000433c:	02d76c63          	bltu	a4,a3,80004374 <fileread+0xba>
    80004340:	0792                	slli	a5,a5,0x4
    80004342:	0001e717          	auipc	a4,0x1e
    80004346:	1ee70713          	addi	a4,a4,494 # 80022530 <devsw>
    8000434a:	97ba                	add	a5,a5,a4
    8000434c:	639c                	ld	a5,0(a5)
    8000434e:	c79d                	beqz	a5,8000437c <fileread+0xc2>
    r = devsw[f->major].read(1, addr, n);
    80004350:	4505                	li	a0,1
    80004352:	9782                	jalr	a5
    80004354:	892a                	mv	s2,a0
    80004356:	64e2                	ld	s1,24(sp)
    80004358:	69a2                	ld	s3,8(sp)
    8000435a:	bf75                	j	80004316 <fileread+0x5c>
    panic("fileread");
    8000435c:	00003517          	auipc	a0,0x3
    80004360:	2fc50513          	addi	a0,a0,764 # 80007658 <etext+0x658>
    80004364:	c8cfc0ef          	jal	800007f0 <panic>
    return -1;
    80004368:	597d                	li	s2,-1
    8000436a:	b775                	j	80004316 <fileread+0x5c>
    8000436c:	597d                	li	s2,-1
    8000436e:	64e2                	ld	s1,24(sp)
    80004370:	69a2                	ld	s3,8(sp)
    80004372:	b755                	j	80004316 <fileread+0x5c>
      return -1;
    80004374:	597d                	li	s2,-1
    80004376:	64e2                	ld	s1,24(sp)
    80004378:	69a2                	ld	s3,8(sp)
    8000437a:	bf71                	j	80004316 <fileread+0x5c>
    8000437c:	597d                	li	s2,-1
    8000437e:	64e2                	ld	s1,24(sp)
    80004380:	69a2                	ld	s3,8(sp)
    80004382:	bf51                	j	80004316 <fileread+0x5c>

0000000080004384 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    80004384:	00954783          	lbu	a5,9(a0)
    80004388:	10078663          	beqz	a5,80004494 <filewrite+0x110>
{
    8000438c:	715d                	addi	sp,sp,-80
    8000438e:	e486                	sd	ra,72(sp)
    80004390:	e0a2                	sd	s0,64(sp)
    80004392:	f84a                	sd	s2,48(sp)
    80004394:	f052                	sd	s4,32(sp)
    80004396:	e85a                	sd	s6,16(sp)
    80004398:	0880                	addi	s0,sp,80
    8000439a:	892a                	mv	s2,a0
    8000439c:	8b2e                	mv	s6,a1
    8000439e:	8a32                	mv	s4,a2
  if (f->writable == 0 || n < 0)
    800043a0:	0e064c63          	bltz	a2,80004498 <filewrite+0x114>
    return -1;

  if (f->type == FD_PIPE) {
    800043a4:	411c                	lw	a5,0(a0)
    800043a6:	4705                	li	a4,1
    800043a8:	02e78763          	beq	a5,a4,800043d6 <filewrite+0x52>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800043ac:	470d                	li	a4,3
    800043ae:	02e78863          	beq	a5,a4,800043de <filewrite+0x5a>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    800043b2:	4709                	li	a4,2
    800043b4:	0ce79563          	bne	a5,a4,8000447e <filewrite+0xfa>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    800043b8:	0ec05663          	blez	a2,800044a4 <filewrite+0x120>
    800043bc:	fc26                	sd	s1,56(sp)
    800043be:	f44e                	sd	s3,40(sp)
    800043c0:	ec56                	sd	s5,24(sp)
    800043c2:	e45e                	sd	s7,8(sp)
    800043c4:	e062                	sd	s8,0(sp)
    int i = 0;
    800043c6:	4981                	li	s3,0
      int n1 = n - i;
      if (n1 > max)
    800043c8:	6b85                	lui	s7,0x1
    800043ca:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800043ce:	6c05                	lui	s8,0x1
    800043d0:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    800043d4:	a8b5                	j	80004450 <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    800043d6:	6908                	ld	a0,16(a0)
    800043d8:	1fe000ef          	jal	800045d6 <pipewrite>
    800043dc:	a851                	j	80004470 <filewrite+0xec>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800043de:	02451783          	lh	a5,36(a0)
    800043e2:	03079693          	slli	a3,a5,0x30
    800043e6:	92c1                	srli	a3,a3,0x30
    800043e8:	4725                	li	a4,9
    800043ea:	0ad76963          	bltu	a4,a3,8000449c <filewrite+0x118>
    800043ee:	0792                	slli	a5,a5,0x4
    800043f0:	0001e717          	auipc	a4,0x1e
    800043f4:	14070713          	addi	a4,a4,320 # 80022530 <devsw>
    800043f8:	97ba                	add	a5,a5,a4
    800043fa:	679c                	ld	a5,8(a5)
    800043fc:	c3d5                	beqz	a5,800044a0 <filewrite+0x11c>
    ret = devsw[f->major].write(1, addr, n);
    800043fe:	4505                	li	a0,1
    80004400:	9782                	jalr	a5
    80004402:	a0bd                	j	80004470 <filewrite+0xec>
      if (n1 > max)
    80004404:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80004408:	8d7ff0ef          	jal	80003cde <begin_op>
      ilock(f->ip);
    8000440c:	01893503          	ld	a0,24(s2)
    80004410:	e85fe0ef          	jal	80003294 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004414:	8756                	mv	a4,s5
    80004416:	02092683          	lw	a3,32(s2)
    8000441a:	01698633          	add	a2,s3,s6
    8000441e:	4585                	li	a1,1
    80004420:	01893503          	ld	a0,24(s2)
    80004424:	b44ff0ef          	jal	80003768 <writei>
    80004428:	84aa                	mv	s1,a0
    8000442a:	00a05763          	blez	a0,80004438 <filewrite+0xb4>
        f->off += r;
    8000442e:	02092783          	lw	a5,32(s2)
    80004432:	9fa9                	addw	a5,a5,a0
    80004434:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004438:	01893503          	ld	a0,24(s2)
    8000443c:	f07fe0ef          	jal	80003342 <iunlock>
      end_op();
    80004440:	925ff0ef          	jal	80003d64 <end_op>

      if (r != n1) {
    80004444:	009a9e63          	bne	s5,s1,80004460 <filewrite+0xdc>
        // error from writei
        break;
      }
      i += r;
    80004448:	013489bb          	addw	s3,s1,s3
    while (i < n) {
    8000444c:	0149da63          	bge	s3,s4,80004460 <filewrite+0xdc>
      int n1 = n - i;
    80004450:	413a04bb          	subw	s1,s4,s3
      if (n1 > max)
    80004454:	0004879b          	sext.w	a5,s1
    80004458:	fafbd6e3          	bge	s7,a5,80004404 <filewrite+0x80>
    8000445c:	84e2                	mv	s1,s8
    8000445e:	b75d                	j	80004404 <filewrite+0x80>
    }
    ret = (i == n ? n : -1);
    80004460:	053a1463          	bne	s4,s3,800044a8 <filewrite+0x124>
    80004464:	8552                	mv	a0,s4
    80004466:	74e2                	ld	s1,56(sp)
    80004468:	79a2                	ld	s3,40(sp)
    8000446a:	6ae2                	ld	s5,24(sp)
    8000446c:	6ba2                	ld	s7,8(sp)
    8000446e:	6c02                	ld	s8,0(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004470:	60a6                	ld	ra,72(sp)
    80004472:	6406                	ld	s0,64(sp)
    80004474:	7942                	ld	s2,48(sp)
    80004476:	7a02                	ld	s4,32(sp)
    80004478:	6b42                	ld	s6,16(sp)
    8000447a:	6161                	addi	sp,sp,80
    8000447c:	8082                	ret
    8000447e:	fc26                	sd	s1,56(sp)
    80004480:	f44e                	sd	s3,40(sp)
    80004482:	ec56                	sd	s5,24(sp)
    80004484:	e45e                	sd	s7,8(sp)
    80004486:	e062                	sd	s8,0(sp)
    panic("filewrite");
    80004488:	00003517          	auipc	a0,0x3
    8000448c:	1e050513          	addi	a0,a0,480 # 80007668 <etext+0x668>
    80004490:	b60fc0ef          	jal	800007f0 <panic>
    return -1;
    80004494:	557d                	li	a0,-1
}
    80004496:	8082                	ret
    return -1;
    80004498:	557d                	li	a0,-1
    8000449a:	bfd9                	j	80004470 <filewrite+0xec>
      return -1;
    8000449c:	557d                	li	a0,-1
    8000449e:	bfc9                	j	80004470 <filewrite+0xec>
    800044a0:	557d                	li	a0,-1
    800044a2:	b7f9                	j	80004470 <filewrite+0xec>
    ret = (i == n ? n : -1);
    800044a4:	8532                	mv	a0,a2
    800044a6:	b7e9                	j	80004470 <filewrite+0xec>
    800044a8:	557d                	li	a0,-1
    800044aa:	74e2                	ld	s1,56(sp)
    800044ac:	79a2                	ld	s3,40(sp)
    800044ae:	6ae2                	ld	s5,24(sp)
    800044b0:	6ba2                	ld	s7,8(sp)
    800044b2:	6c02                	ld	s8,0(sp)
    800044b4:	bf75                	j	80004470 <filewrite+0xec>

00000000800044b6 <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800044b6:	7179                	addi	sp,sp,-48
    800044b8:	f406                	sd	ra,40(sp)
    800044ba:	f022                	sd	s0,32(sp)
    800044bc:	ec26                	sd	s1,24(sp)
    800044be:	e052                	sd	s4,0(sp)
    800044c0:	1800                	addi	s0,sp,48
    800044c2:	84aa                	mv	s1,a0
    800044c4:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800044c6:	0005b023          	sd	zero,0(a1)
    800044ca:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800044ce:	c19ff0ef          	jal	800040e6 <filealloc>
    800044d2:	e088                	sd	a0,0(s1)
    800044d4:	c549                	beqz	a0,8000455e <pipealloc+0xa8>
    800044d6:	c11ff0ef          	jal	800040e6 <filealloc>
    800044da:	00aa3023          	sd	a0,0(s4)
    800044de:	cd25                	beqz	a0,80004556 <pipealloc+0xa0>
    800044e0:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    800044e2:	e28fc0ef          	jal	80000b0a <kalloc>
    800044e6:	892a                	mv	s2,a0
    800044e8:	c12d                	beqz	a0,8000454a <pipealloc+0x94>
    800044ea:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    800044ec:	4985                	li	s3,1
    800044ee:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    800044f2:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    800044f6:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    800044fa:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    800044fe:	00003597          	auipc	a1,0x3
    80004502:	ee258593          	addi	a1,a1,-286 # 800073e0 <etext+0x3e0>
    80004506:	e54fc0ef          	jal	80000b5a <initlock>
  (*f0)->type = FD_PIPE;
    8000450a:	609c                	ld	a5,0(s1)
    8000450c:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004510:	609c                	ld	a5,0(s1)
    80004512:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004516:	609c                	ld	a5,0(s1)
    80004518:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    8000451c:	609c                	ld	a5,0(s1)
    8000451e:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004522:	000a3783          	ld	a5,0(s4)
    80004526:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    8000452a:	000a3783          	ld	a5,0(s4)
    8000452e:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004532:	000a3783          	ld	a5,0(s4)
    80004536:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    8000453a:	000a3783          	ld	a5,0(s4)
    8000453e:	0127b823          	sd	s2,16(a5)
  return 0;
    80004542:	4501                	li	a0,0
    80004544:	6942                	ld	s2,16(sp)
    80004546:	69a2                	ld	s3,8(sp)
    80004548:	a01d                	j	8000456e <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    8000454a:	6088                	ld	a0,0(s1)
    8000454c:	c119                	beqz	a0,80004552 <pipealloc+0x9c>
    8000454e:	6942                	ld	s2,16(sp)
    80004550:	a029                	j	8000455a <pipealloc+0xa4>
    80004552:	6942                	ld	s2,16(sp)
    80004554:	a029                	j	8000455e <pipealloc+0xa8>
    80004556:	6088                	ld	a0,0(s1)
    80004558:	c10d                	beqz	a0,8000457a <pipealloc+0xc4>
    fileclose(*f0);
    8000455a:	c31ff0ef          	jal	8000418a <fileclose>
  if (*f1)
    8000455e:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004562:	557d                	li	a0,-1
  if (*f1)
    80004564:	c789                	beqz	a5,8000456e <pipealloc+0xb8>
    fileclose(*f1);
    80004566:	853e                	mv	a0,a5
    80004568:	c23ff0ef          	jal	8000418a <fileclose>
  return -1;
    8000456c:	557d                	li	a0,-1
}
    8000456e:	70a2                	ld	ra,40(sp)
    80004570:	7402                	ld	s0,32(sp)
    80004572:	64e2                	ld	s1,24(sp)
    80004574:	6a02                	ld	s4,0(sp)
    80004576:	6145                	addi	sp,sp,48
    80004578:	8082                	ret
  return -1;
    8000457a:	557d                	li	a0,-1
    8000457c:	bfcd                	j	8000456e <pipealloc+0xb8>

000000008000457e <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    8000457e:	1101                	addi	sp,sp,-32
    80004580:	ec06                	sd	ra,24(sp)
    80004582:	e822                	sd	s0,16(sp)
    80004584:	e426                	sd	s1,8(sp)
    80004586:	e04a                	sd	s2,0(sp)
    80004588:	1000                	addi	s0,sp,32
    8000458a:	84aa                	mv	s1,a0
    8000458c:	892e                	mv	s2,a1
  acquire(&pi->lock);
    8000458e:	e42fc0ef          	jal	80000bd0 <acquire>
  if (writable) {
    80004592:	02090763          	beqz	s2,800045c0 <pipeclose+0x42>
    pi->writeopen = 0;
    80004596:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    8000459a:	21848513          	addi	a0,s1,536
    8000459e:	9c1fd0ef          	jal	80001f5e <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    800045a2:	2204b783          	ld	a5,544(s1)
    800045a6:	e785                	bnez	a5,800045ce <pipeclose+0x50>
    release(&pi->lock);
    800045a8:	8526                	mv	a0,s1
    800045aa:	eb2fc0ef          	jal	80000c5c <release>
    kfree((char *)pi);
    800045ae:	8526                	mv	a0,s1
    800045b0:	c78fc0ef          	jal	80000a28 <kfree>
  } else
    release(&pi->lock);
}
    800045b4:	60e2                	ld	ra,24(sp)
    800045b6:	6442                	ld	s0,16(sp)
    800045b8:	64a2                	ld	s1,8(sp)
    800045ba:	6902                	ld	s2,0(sp)
    800045bc:	6105                	addi	sp,sp,32
    800045be:	8082                	ret
    pi->readopen = 0;
    800045c0:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800045c4:	21c48513          	addi	a0,s1,540
    800045c8:	997fd0ef          	jal	80001f5e <wakeup>
    800045cc:	bfd9                	j	800045a2 <pipeclose+0x24>
    release(&pi->lock);
    800045ce:	8526                	mv	a0,s1
    800045d0:	e8cfc0ef          	jal	80000c5c <release>
}
    800045d4:	b7c5                	j	800045b4 <pipeclose+0x36>

00000000800045d6 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800045d6:	711d                	addi	sp,sp,-96
    800045d8:	ec86                	sd	ra,88(sp)
    800045da:	e8a2                	sd	s0,80(sp)
    800045dc:	e4a6                	sd	s1,72(sp)
    800045de:	e0ca                	sd	s2,64(sp)
    800045e0:	fc4e                	sd	s3,56(sp)
    800045e2:	f852                	sd	s4,48(sp)
    800045e4:	f456                	sd	s5,40(sp)
    800045e6:	1080                	addi	s0,sp,96
    800045e8:	84aa                	mv	s1,a0
    800045ea:	8aae                	mv	s5,a1
    800045ec:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    800045ee:	af4fd0ef          	jal	800018e2 <myproc>
    800045f2:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    800045f4:	8526                	mv	a0,s1
    800045f6:	ddafc0ef          	jal	80000bd0 <acquire>
  while (i < n) {
    800045fa:	0d405e63          	blez	s4,800046d6 <pipewrite+0x100>
    800045fe:	f05a                	sd	s6,32(sp)
    80004600:	ec5e                	sd	s7,24(sp)
    80004602:	e862                	sd	s8,16(sp)
  int i = 0;
    80004604:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004606:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004608:	21848c13          	addi	s8,s1,536
      sleep_prepare(&pi->nwrite);
    8000460c:	21c48b93          	addi	s7,s1,540
    80004610:	a091                	j	80004654 <pipewrite+0x7e>
      release(&pi->lock);
    80004612:	8526                	mv	a0,s1
    80004614:	e48fc0ef          	jal	80000c5c <release>
      return -1;
    80004618:	597d                	li	s2,-1
    8000461a:	7b02                	ld	s6,32(sp)
    8000461c:	6be2                	ld	s7,24(sp)
    8000461e:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004620:	854a                	mv	a0,s2
    80004622:	60e6                	ld	ra,88(sp)
    80004624:	6446                	ld	s0,80(sp)
    80004626:	64a6                	ld	s1,72(sp)
    80004628:	6906                	ld	s2,64(sp)
    8000462a:	79e2                	ld	s3,56(sp)
    8000462c:	7a42                	ld	s4,48(sp)
    8000462e:	7aa2                	ld	s5,40(sp)
    80004630:	6125                	addi	sp,sp,96
    80004632:	8082                	ret
      wakeup(&pi->nread);
    80004634:	8562                	mv	a0,s8
    80004636:	929fd0ef          	jal	80001f5e <wakeup>
      sleep_prepare(&pi->nwrite);
    8000463a:	855e                	mv	a0,s7
    8000463c:	8b7fd0ef          	jal	80001ef2 <sleep_prepare>
      release(&pi->lock);
    80004640:	8526                	mv	a0,s1
    80004642:	e1afc0ef          	jal	80000c5c <release>
      sleep();
    80004646:	8e9fd0ef          	jal	80001f2e <sleep>
      acquire(&pi->lock);
    8000464a:	8526                	mv	a0,s1
    8000464c:	d84fc0ef          	jal	80000bd0 <acquire>
  while (i < n) {
    80004650:	07495863          	bge	s2,s4,800046c0 <pipewrite+0xea>
    if (pi->readopen == 0 || killed(pr)) {
    80004654:	2204a783          	lw	a5,544(s1)
    80004658:	dfcd                	beqz	a5,80004612 <pipewrite+0x3c>
    8000465a:	854e                	mv	a0,s3
    8000465c:	af1fd0ef          	jal	8000214c <killed>
    80004660:	f94d                	bnez	a0,80004612 <pipewrite+0x3c>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80004662:	2184a783          	lw	a5,536(s1)
    80004666:	21c4a703          	lw	a4,540(s1)
    8000466a:	2007879b          	addiw	a5,a5,512
    8000466e:	fcf703e3          	beq	a4,a5,80004634 <pipewrite+0x5e>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80004672:	4705                	li	a4,1
    80004674:	015906b3          	add	a3,s2,s5
    80004678:	faf40613          	addi	a2,s0,-81
    8000467c:	0489b583          	ld	a1,72(s3)
    80004680:	0509b503          	ld	a0,80(s3)
    80004684:	f81fc0ef          	jal	80001604 <copyin>
    80004688:	03650163          	beq	a0,s6,800046aa <pipewrite+0xd4>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    8000468c:	21c4a783          	lw	a5,540(s1)
    80004690:	0017871b          	addiw	a4,a5,1
    80004694:	20e4ae23          	sw	a4,540(s1)
    80004698:	1ff7f793          	andi	a5,a5,511
    8000469c:	97a6                	add	a5,a5,s1
    8000469e:	faf44703          	lbu	a4,-81(s0)
    800046a2:	00e78c23          	sb	a4,24(a5)
      i++;
    800046a6:	2905                	addiw	s2,s2,1
    800046a8:	b765                	j	80004650 <pipewrite+0x7a>
        if (i == 0)
    800046aa:	00090663          	beqz	s2,800046b6 <pipewrite+0xe0>
    800046ae:	7b02                	ld	s6,32(sp)
    800046b0:	6be2                	ld	s7,24(sp)
    800046b2:	6c42                	ld	s8,16(sp)
    800046b4:	a809                	j	800046c6 <pipewrite+0xf0>
          i = -1;
    800046b6:	892a                	mv	s2,a0
        break;
    800046b8:	7b02                	ld	s6,32(sp)
    800046ba:	6be2                	ld	s7,24(sp)
    800046bc:	6c42                	ld	s8,16(sp)
    800046be:	a021                	j	800046c6 <pipewrite+0xf0>
    800046c0:	7b02                	ld	s6,32(sp)
    800046c2:	6be2                	ld	s7,24(sp)
    800046c4:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    800046c6:	21848513          	addi	a0,s1,536
    800046ca:	895fd0ef          	jal	80001f5e <wakeup>
  release(&pi->lock);
    800046ce:	8526                	mv	a0,s1
    800046d0:	d8cfc0ef          	jal	80000c5c <release>
  return i;
    800046d4:	b7b1                	j	80004620 <pipewrite+0x4a>
  int i = 0;
    800046d6:	4901                	li	s2,0
    800046d8:	b7fd                	j	800046c6 <pipewrite+0xf0>

00000000800046da <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800046da:	715d                	addi	sp,sp,-80
    800046dc:	e486                	sd	ra,72(sp)
    800046de:	e0a2                	sd	s0,64(sp)
    800046e0:	fc26                	sd	s1,56(sp)
    800046e2:	f84a                	sd	s2,48(sp)
    800046e4:	f44e                	sd	s3,40(sp)
    800046e6:	f052                	sd	s4,32(sp)
    800046e8:	ec56                	sd	s5,24(sp)
    800046ea:	e85a                	sd	s6,16(sp)
    800046ec:	0880                	addi	s0,sp,80
    800046ee:	84aa                	mv	s1,a0
    800046f0:	8a2e                	mv	s4,a1
    800046f2:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800046f4:	9eefd0ef          	jal	800018e2 <myproc>
    800046f8:	89aa                	mv	s3,a0
  char ch;

  acquire(&pi->lock);
    800046fa:	8526                	mv	a0,s1
    800046fc:	cd4fc0ef          	jal	80000bd0 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004700:	21848b13          	addi	s6,s1,536
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80004704:	4901                	li	s2,0
    80004706:	09505663          	blez	s5,80004792 <piperead+0xb8>
    8000470a:	2184a703          	lw	a4,536(s1)
    8000470e:	21c4a783          	lw	a5,540(s1)
    80004712:	02f71b63          	bne	a4,a5,80004748 <piperead+0x6e>
    80004716:	2244a903          	lw	s2,548(s1)
    8000471a:	02090863          	beqz	s2,8000474a <piperead+0x70>
    if (killed(pr)) {
    8000471e:	854e                	mv	a0,s3
    80004720:	a2dfd0ef          	jal	8000214c <killed>
    80004724:	ed09                	bnez	a0,8000473e <piperead+0x64>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80004726:	855a                	mv	a0,s6
    80004728:	fcafd0ef          	jal	80001ef2 <sleep_prepare>
    release(&pi->lock);
    8000472c:	8526                	mv	a0,s1
    8000472e:	d2efc0ef          	jal	80000c5c <release>
    sleep();
    80004732:	ffcfd0ef          	jal	80001f2e <sleep>
    acquire(&pi->lock);
    80004736:	8526                	mv	a0,s1
    80004738:	c98fc0ef          	jal	80000bd0 <acquire>
  while (n > 0 && pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    8000473c:	b7f9                	j	8000470a <piperead+0x30>
      release(&pi->lock);
    8000473e:	8526                	mv	a0,s1
    80004740:	d1cfc0ef          	jal	80000c5c <release>
      return -1;
    80004744:	597d                	li	s2,-1
    80004746:	a8a9                	j	800047a0 <piperead+0xc6>
    80004748:	4901                	li	s2,0
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    8000474a:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    8000474c:	2184a783          	lw	a5,536(s1)
    80004750:	21c4a703          	lw	a4,540(s1)
    80004754:	02f70f63          	beq	a4,a5,80004792 <piperead+0xb8>
    ch = pi->data[pi->nread % PIPESIZE];
    80004758:	1ff7f793          	andi	a5,a5,511
    8000475c:	97a6                	add	a5,a5,s1
    8000475e:	0187c783          	lbu	a5,24(a5)
    80004762:	faf40fa3          	sb	a5,-65(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80004766:	4705                	li	a4,1
    80004768:	fbf40693          	addi	a3,s0,-65
    8000476c:	8652                	mv	a2,s4
    8000476e:	0489b583          	ld	a1,72(s3)
    80004772:	0509b503          	ld	a0,80(s3)
    80004776:	da3fc0ef          	jal	80001518 <copyout>
    8000477a:	03650e63          	beq	a0,s6,800047b6 <piperead+0xdc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    8000477e:	2184a783          	lw	a5,536(s1)
    80004782:	2785                	addiw	a5,a5,1
    80004784:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80004788:	2905                	addiw	s2,s2,1
    8000478a:	0a05                	addi	s4,s4,1
    8000478c:	fd2a90e3          	bne	s5,s2,8000474c <piperead+0x72>
    80004790:	8956                	mv	s2,s5
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80004792:	21c48513          	addi	a0,s1,540
    80004796:	fc8fd0ef          	jal	80001f5e <wakeup>
  release(&pi->lock);
    8000479a:	8526                	mv	a0,s1
    8000479c:	cc0fc0ef          	jal	80000c5c <release>
  return i;
}
    800047a0:	854a                	mv	a0,s2
    800047a2:	60a6                	ld	ra,72(sp)
    800047a4:	6406                	ld	s0,64(sp)
    800047a6:	74e2                	ld	s1,56(sp)
    800047a8:	7942                	ld	s2,48(sp)
    800047aa:	79a2                	ld	s3,40(sp)
    800047ac:	7a02                	ld	s4,32(sp)
    800047ae:	6ae2                	ld	s5,24(sp)
    800047b0:	6b42                	ld	s6,16(sp)
    800047b2:	6161                	addi	sp,sp,80
    800047b4:	8082                	ret
      if (i == 0)
    800047b6:	fc091ee3          	bnez	s2,80004792 <piperead+0xb8>
        i = -1;
    800047ba:	892a                	mv	s2,a0
    800047bc:	bfd9                	j	80004792 <piperead+0xb8>

00000000800047be <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    800047be:	1141                	addi	sp,sp,-16
    800047c0:	e422                	sd	s0,8(sp)
    800047c2:	0800                	addi	s0,sp,16
    800047c4:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    800047c6:	8905                	andi	a0,a0,1
    800047c8:	050e                	slli	a0,a0,0x3
    perm = PTE_X;
  if (flags & 0x2)
    800047ca:	8b89                	andi	a5,a5,2
    800047cc:	c399                	beqz	a5,800047d2 <flags2perm+0x14>
    perm |= PTE_W;
    800047ce:	00456513          	ori	a0,a0,4
  return perm;
}
    800047d2:	6422                	ld	s0,8(sp)
    800047d4:	0141                	addi	sp,sp,16
    800047d6:	8082                	ret

00000000800047d8 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    800047d8:	df010113          	addi	sp,sp,-528
    800047dc:	20113423          	sd	ra,520(sp)
    800047e0:	20813023          	sd	s0,512(sp)
    800047e4:	ffa6                	sd	s1,504(sp)
    800047e6:	fbca                	sd	s2,496(sp)
    800047e8:	0c00                	addi	s0,sp,528
    800047ea:	892a                	mv	s2,a0
    800047ec:	dea43c23          	sd	a0,-520(s0)
    800047f0:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800047f4:	8eefd0ef          	jal	800018e2 <myproc>
    800047f8:	84aa                	mv	s1,a0

  begin_op();
    800047fa:	ce4ff0ef          	jal	80003cde <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    800047fe:	854a                	mv	a0,s2
    80004800:	b0aff0ef          	jal	80003b0a <namei>
    80004804:	c931                	beqz	a0,80004858 <kexec+0x80>
    80004806:	f3d2                	sd	s4,480(sp)
    80004808:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    8000480a:	a8bfe0ef          	jal	80003294 <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    8000480e:	04000713          	li	a4,64
    80004812:	4681                	li	a3,0
    80004814:	e5040613          	addi	a2,s0,-432
    80004818:	4581                	li	a1,0
    8000481a:	8552                	mv	a0,s4
    8000481c:	e51fe0ef          	jal	8000366c <readi>
    80004820:	04000793          	li	a5,64
    80004824:	00f51a63          	bne	a0,a5,80004838 <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004828:	e5042703          	lw	a4,-432(s0)
    8000482c:	464c47b7          	lui	a5,0x464c4
    80004830:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004834:	02f70663          	beq	a4,a5,80004860 <kexec+0x88>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80004838:	8552                	mv	a0,s4
    8000483a:	cadfe0ef          	jal	800034e6 <iunlockput>
    end_op();
    8000483e:	d26ff0ef          	jal	80003d64 <end_op>
  }
  return -1;
    80004842:	557d                	li	a0,-1
    80004844:	7a1e                	ld	s4,480(sp)
}
    80004846:	20813083          	ld	ra,520(sp)
    8000484a:	20013403          	ld	s0,512(sp)
    8000484e:	74fe                	ld	s1,504(sp)
    80004850:	795e                	ld	s2,496(sp)
    80004852:	21010113          	addi	sp,sp,528
    80004856:	8082                	ret
    end_op();
    80004858:	d0cff0ef          	jal	80003d64 <end_op>
    return -1;
    8000485c:	557d                	li	a0,-1
    8000485e:	b7e5                	j	80004846 <kexec+0x6e>
    80004860:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80004862:	8526                	mv	a0,s1
    80004864:	980fd0ef          	jal	800019e4 <proc_pagetable>
    80004868:	8b2a                	mv	s6,a0
    8000486a:	2c050963          	beqz	a0,80004b3c <kexec+0x364>
    8000486e:	f7ce                	sd	s3,488(sp)
    80004870:	efd6                	sd	s5,472(sp)
    80004872:	e7de                	sd	s7,456(sp)
    80004874:	e3e2                	sd	s8,448(sp)
    80004876:	ff66                	sd	s9,440(sp)
    80004878:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    8000487a:	e7042d03          	lw	s10,-400(s0)
    8000487e:	e8845783          	lhu	a5,-376(s0)
    80004882:	12078863          	beqz	a5,800049b2 <kexec+0x1da>
    80004886:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004888:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    8000488a:	4d81                	li	s11,0
    if (ph.vaddr % PGSIZE != 0)
    8000488c:	6c85                	lui	s9,0x1
    8000488e:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004892:	def43823          	sd	a5,-528(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80004896:	6a85                	lui	s5,0x1
    80004898:	a085                	j	800048f8 <kexec+0x120>
      panic("loadseg: address should exist");
    8000489a:	00003517          	auipc	a0,0x3
    8000489e:	dde50513          	addi	a0,a0,-546 # 80007678 <etext+0x678>
    800048a2:	f4ffb0ef          	jal	800007f0 <panic>
    if (sz - i < PGSIZE)
    800048a6:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    800048a8:	8726                	mv	a4,s1
    800048aa:	012c06bb          	addw	a3,s8,s2
    800048ae:	4581                	li	a1,0
    800048b0:	8552                	mv	a0,s4
    800048b2:	dbbfe0ef          	jal	8000366c <readi>
    800048b6:	2501                	sext.w	a0,a0
    800048b8:	24a49863          	bne	s1,a0,80004b08 <kexec+0x330>
  for (i = 0; i < sz; i += PGSIZE) {
    800048bc:	012a893b          	addw	s2,s5,s2
    800048c0:	03397363          	bgeu	s2,s3,800048e6 <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    800048c4:	02091593          	slli	a1,s2,0x20
    800048c8:	9181                	srli	a1,a1,0x20
    800048ca:	95de                	add	a1,a1,s7
    800048cc:	855a                	mv	a0,s6
    800048ce:	ed6fc0ef          	jal	80000fa4 <walkaddr>
    800048d2:	862a                	mv	a2,a0
    if (pa == 0)
    800048d4:	d179                	beqz	a0,8000489a <kexec+0xc2>
    if (sz - i < PGSIZE)
    800048d6:	412984bb          	subw	s1,s3,s2
    800048da:	0004879b          	sext.w	a5,s1
    800048de:	fcfcf4e3          	bgeu	s9,a5,800048a6 <kexec+0xce>
    800048e2:	84d6                	mv	s1,s5
    800048e4:	b7c9                	j	800048a6 <kexec+0xce>
    sz = sz1;
    800048e6:	e0843903          	ld	s2,-504(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    800048ea:	2d85                	addiw	s11,s11,1
    800048ec:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    800048f0:	e8845783          	lhu	a5,-376(s0)
    800048f4:	08fdd063          	bge	s11,a5,80004974 <kexec+0x19c>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800048f8:	2d01                	sext.w	s10,s10
    800048fa:	03800713          	li	a4,56
    800048fe:	86ea                	mv	a3,s10
    80004900:	e1840613          	addi	a2,s0,-488
    80004904:	4581                	li	a1,0
    80004906:	8552                	mv	a0,s4
    80004908:	d65fe0ef          	jal	8000366c <readi>
    8000490c:	03800793          	li	a5,56
    80004910:	1cf51463          	bne	a0,a5,80004ad8 <kexec+0x300>
    if (ph.type != ELF_PROG_LOAD)
    80004914:	e1842783          	lw	a5,-488(s0)
    80004918:	4705                	li	a4,1
    8000491a:	fce798e3          	bne	a5,a4,800048ea <kexec+0x112>
    if (ph.memsz < ph.filesz)
    8000491e:	e4043483          	ld	s1,-448(s0)
    80004922:	e3843783          	ld	a5,-456(s0)
    80004926:	1af4ed63          	bltu	s1,a5,80004ae0 <kexec+0x308>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    8000492a:	e2843783          	ld	a5,-472(s0)
    8000492e:	94be                	add	s1,s1,a5
    80004930:	1af4ec63          	bltu	s1,a5,80004ae8 <kexec+0x310>
    if (ph.vaddr % PGSIZE != 0)
    80004934:	df043703          	ld	a4,-528(s0)
    80004938:	8ff9                	and	a5,a5,a4
    8000493a:	1a079b63          	bnez	a5,80004af0 <kexec+0x318>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    8000493e:	e1c42503          	lw	a0,-484(s0)
    80004942:	e7dff0ef          	jal	800047be <flags2perm>
    80004946:	86aa                	mv	a3,a0
    80004948:	8626                	mv	a2,s1
    8000494a:	85ca                	mv	a1,s2
    8000494c:	855a                	mv	a0,s6
    8000494e:	92ffc0ef          	jal	8000127c <uvmalloc>
    80004952:	e0a43423          	sd	a0,-504(s0)
    80004956:	1a050163          	beqz	a0,80004af8 <kexec+0x320>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    8000495a:	e2843b83          	ld	s7,-472(s0)
    8000495e:	e2042c03          	lw	s8,-480(s0)
    80004962:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80004966:	00098463          	beqz	s3,8000496e <kexec+0x196>
    8000496a:	4901                	li	s2,0
    8000496c:	bfa1                	j	800048c4 <kexec+0xec>
    sz = sz1;
    8000496e:	e0843903          	ld	s2,-504(s0)
    80004972:	bfa5                	j	800048ea <kexec+0x112>
    80004974:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004976:	8552                	mv	a0,s4
    80004978:	b6ffe0ef          	jal	800034e6 <iunlockput>
  end_op();
    8000497c:	be8ff0ef          	jal	80003d64 <end_op>
  p = myproc();
    80004980:	f63fc0ef          	jal	800018e2 <myproc>
    80004984:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80004986:	04853a03          	ld	s4,72(a0)
  sz = PGROUNDUP(sz);
    8000498a:	6b85                	lui	s7,0x1
    8000498c:	1bfd                	addi	s7,s7,-1 # fff <_entry-0x7ffff001>
    8000498e:	9bca                	add	s7,s7,s2
    80004990:	77fd                	lui	a5,0xfffff
    80004992:	00fbfbb3          	and	s7,s7,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80004996:	4691                	li	a3,4
    80004998:	6609                	lui	a2,0x2
    8000499a:	965e                	add	a2,a2,s7
    8000499c:	85de                	mv	a1,s7
    8000499e:	855a                	mv	a0,s6
    800049a0:	8ddfc0ef          	jal	8000127c <uvmalloc>
    800049a4:	e0a43423          	sd	a0,-504(s0)
    800049a8:	e519                	bnez	a0,800049b6 <kexec+0x1de>
  if (pagetable)
    800049aa:	e1743423          	sd	s7,-504(s0)
    800049ae:	4a01                	li	s4,0
    800049b0:	aaa9                	j	80004b0a <kexec+0x332>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800049b2:	4901                	li	s2,0
    800049b4:	b7c9                	j	80004976 <kexec+0x19e>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    800049b6:	75f9                	lui	a1,0xffffe
    800049b8:	8baa                	mv	s7,a0
    800049ba:	95aa                	add	a1,a1,a0
    800049bc:	855a                	mv	a0,s6
    800049be:	a95fc0ef          	jal	80001452 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    800049c2:	7afd                	lui	s5,0xfffff
    800049c4:	9ade                	add	s5,s5,s7
  for (argc = 0; argv[argc]; argc++) {
    800049c6:	e0043783          	ld	a5,-512(s0)
    800049ca:	6388                	ld	a0,0(a5)
    800049cc:	c15d                	beqz	a0,80004a72 <kexec+0x29a>
    800049ce:	e9040913          	addi	s2,s0,-368
    800049d2:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    800049d4:	c30fc0ef          	jal	80000e04 <strlen>
    800049d8:	0015079b          	addiw	a5,a0,1
    800049dc:	40fb87b3          	sub	a5,s7,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    800049e0:	ff07fb93          	andi	s7,a5,-16
    if (sp < stackbase)
    800049e4:	115bee63          	bltu	s7,s5,80004b00 <kexec+0x328>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    800049e8:	e0043c83          	ld	s9,-512(s0)
    800049ec:	000cbc03          	ld	s8,0(s9)
    800049f0:	8562                	mv	a0,s8
    800049f2:	c12fc0ef          	jal	80000e04 <strlen>
    800049f6:	0015071b          	addiw	a4,a0,1
    800049fa:	86e2                	mv	a3,s8
    800049fc:	865e                	mv	a2,s7
    800049fe:	e0843583          	ld	a1,-504(s0)
    80004a02:	855a                	mv	a0,s6
    80004a04:	b15fc0ef          	jal	80001518 <copyout>
    80004a08:	0e054e63          	bltz	a0,80004b04 <kexec+0x32c>
    ustack[argc] = sp;
    80004a0c:	01793023          	sd	s7,0(s2)
  for (argc = 0; argv[argc]; argc++) {
    80004a10:	0485                	addi	s1,s1,1
    80004a12:	008c8793          	addi	a5,s9,8
    80004a16:	e0f43023          	sd	a5,-512(s0)
    80004a1a:	008cb503          	ld	a0,8(s9)
    80004a1e:	0921                	addi	s2,s2,8
    80004a20:	f955                	bnez	a0,800049d4 <kexec+0x1fc>
  ustack[argc] = 0;
    80004a22:	00349793          	slli	a5,s1,0x3
    80004a26:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdb8c8>
    80004a2a:	97a2                	add	a5,a5,s0
    80004a2c:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80004a30:	00148713          	addi	a4,s1,1
    80004a34:	070e                	slli	a4,a4,0x3
    80004a36:	40eb8933          	sub	s2,s7,a4
  sp -= sp % 16;
    80004a3a:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004a3e:	e0843583          	ld	a1,-504(s0)
    80004a42:	8bae                	mv	s7,a1
  if (sp < stackbase)
    80004a44:	f75963e3          	bltu	s2,s5,800049aa <kexec+0x1d2>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80004a48:	e9040693          	addi	a3,s0,-368
    80004a4c:	864a                	mv	a2,s2
    80004a4e:	855a                	mv	a0,s6
    80004a50:	ac9fc0ef          	jal	80001518 <copyout>
    80004a54:	0e054663          	bltz	a0,80004b40 <kexec+0x368>
  p->trapframe->a1 = sp;
    80004a58:	0589b783          	ld	a5,88(s3)
    80004a5c:	0727bc23          	sd	s2,120(a5)
  for (last = s = path; *s; s++)
    80004a60:	df843783          	ld	a5,-520(s0)
    80004a64:	0007c703          	lbu	a4,0(a5)
    80004a68:	c315                	beqz	a4,80004a8c <kexec+0x2b4>
    80004a6a:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004a6c:	02f00693          	li	a3,47
    80004a70:	a809                	j	80004a82 <kexec+0x2aa>
  sp = sz;
    80004a72:	e0843b83          	ld	s7,-504(s0)
  for (argc = 0; argv[argc]; argc++) {
    80004a76:	4481                	li	s1,0
    80004a78:	b76d                	j	80004a22 <kexec+0x24a>
  for (last = s = path; *s; s++)
    80004a7a:	0785                	addi	a5,a5,1
    80004a7c:	fff7c703          	lbu	a4,-1(a5)
    80004a80:	c711                	beqz	a4,80004a8c <kexec+0x2b4>
    if (*s == '/')
    80004a82:	fed71ce3          	bne	a4,a3,80004a7a <kexec+0x2a2>
      last = s + 1;
    80004a86:	def43c23          	sd	a5,-520(s0)
    80004a8a:	bfc5                	j	80004a7a <kexec+0x2a2>
  safestrcpy(p->name, last, sizeof(p->name));
    80004a8c:	4641                	li	a2,16
    80004a8e:	df843583          	ld	a1,-520(s0)
    80004a92:	15898513          	addi	a0,s3,344
    80004a96:	b3cfc0ef          	jal	80000dd2 <safestrcpy>
  oldpagetable = p->pagetable;
    80004a9a:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80004a9e:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80004aa2:	e0843783          	ld	a5,-504(s0)
    80004aa6:	04f9b423          	sd	a5,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004aaa:	0589b783          	ld	a5,88(s3)
    80004aae:	e6843703          	ld	a4,-408(s0)
    80004ab2:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004ab4:	0589b783          	ld	a5,88(s3)
    80004ab8:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004abc:	85d2                	mv	a1,s4
    80004abe:	fabfc0ef          	jal	80001a68 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004ac2:	0004851b          	sext.w	a0,s1
    80004ac6:	79be                	ld	s3,488(sp)
    80004ac8:	7a1e                	ld	s4,480(sp)
    80004aca:	6afe                	ld	s5,472(sp)
    80004acc:	6b5e                	ld	s6,464(sp)
    80004ace:	6bbe                	ld	s7,456(sp)
    80004ad0:	6c1e                	ld	s8,448(sp)
    80004ad2:	7cfa                	ld	s9,440(sp)
    80004ad4:	7d5a                	ld	s10,432(sp)
    80004ad6:	bb85                	j	80004846 <kexec+0x6e>
    80004ad8:	e1243423          	sd	s2,-504(s0)
    80004adc:	7dba                	ld	s11,424(sp)
    80004ade:	a035                	j	80004b0a <kexec+0x332>
    80004ae0:	e1243423          	sd	s2,-504(s0)
    80004ae4:	7dba                	ld	s11,424(sp)
    80004ae6:	a015                	j	80004b0a <kexec+0x332>
    80004ae8:	e1243423          	sd	s2,-504(s0)
    80004aec:	7dba                	ld	s11,424(sp)
    80004aee:	a831                	j	80004b0a <kexec+0x332>
    80004af0:	e1243423          	sd	s2,-504(s0)
    80004af4:	7dba                	ld	s11,424(sp)
    80004af6:	a811                	j	80004b0a <kexec+0x332>
    80004af8:	e1243423          	sd	s2,-504(s0)
    80004afc:	7dba                	ld	s11,424(sp)
    80004afe:	a031                	j	80004b0a <kexec+0x332>
  ip = 0;
    80004b00:	4a01                	li	s4,0
    80004b02:	a021                	j	80004b0a <kexec+0x332>
    80004b04:	4a01                	li	s4,0
  if (pagetable)
    80004b06:	a011                	j	80004b0a <kexec+0x332>
    80004b08:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004b0a:	e0843583          	ld	a1,-504(s0)
    80004b0e:	855a                	mv	a0,s6
    80004b10:	f59fc0ef          	jal	80001a68 <proc_freepagetable>
  return -1;
    80004b14:	557d                	li	a0,-1
  if (ip) {
    80004b16:	000a1b63          	bnez	s4,80004b2c <kexec+0x354>
    80004b1a:	79be                	ld	s3,488(sp)
    80004b1c:	7a1e                	ld	s4,480(sp)
    80004b1e:	6afe                	ld	s5,472(sp)
    80004b20:	6b5e                	ld	s6,464(sp)
    80004b22:	6bbe                	ld	s7,456(sp)
    80004b24:	6c1e                	ld	s8,448(sp)
    80004b26:	7cfa                	ld	s9,440(sp)
    80004b28:	7d5a                	ld	s10,432(sp)
    80004b2a:	bb31                	j	80004846 <kexec+0x6e>
    80004b2c:	79be                	ld	s3,488(sp)
    80004b2e:	6afe                	ld	s5,472(sp)
    80004b30:	6b5e                	ld	s6,464(sp)
    80004b32:	6bbe                	ld	s7,456(sp)
    80004b34:	6c1e                	ld	s8,448(sp)
    80004b36:	7cfa                	ld	s9,440(sp)
    80004b38:	7d5a                	ld	s10,432(sp)
    80004b3a:	b9fd                	j	80004838 <kexec+0x60>
    80004b3c:	6b5e                	ld	s6,464(sp)
    80004b3e:	b9ed                	j	80004838 <kexec+0x60>
  sz = sz1;
    80004b40:	e0843b83          	ld	s7,-504(s0)
    80004b44:	b59d                	j	800049aa <kexec+0x1d2>

0000000080004b46 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004b46:	7179                	addi	sp,sp,-48
    80004b48:	f406                	sd	ra,40(sp)
    80004b4a:	f022                	sd	s0,32(sp)
    80004b4c:	ec26                	sd	s1,24(sp)
    80004b4e:	e84a                	sd	s2,16(sp)
    80004b50:	1800                	addi	s0,sp,48
    80004b52:	892e                	mv	s2,a1
    80004b54:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004b56:	fdc40593          	addi	a1,s0,-36
    80004b5a:	ccffd0ef          	jal	80002828 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004b5e:	fdc42703          	lw	a4,-36(s0)
    80004b62:	47bd                	li	a5,15
    80004b64:	02e7e963          	bltu	a5,a4,80004b96 <argfd+0x50>
    80004b68:	d7bfc0ef          	jal	800018e2 <myproc>
    80004b6c:	fdc42703          	lw	a4,-36(s0)
    80004b70:	01a70793          	addi	a5,a4,26
    80004b74:	078e                	slli	a5,a5,0x3
    80004b76:	953e                	add	a0,a0,a5
    80004b78:	611c                	ld	a5,0(a0)
    80004b7a:	c385                	beqz	a5,80004b9a <argfd+0x54>
    return -1;
  if (pfd)
    80004b7c:	00090463          	beqz	s2,80004b84 <argfd+0x3e>
    *pfd = fd;
    80004b80:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    80004b84:	4501                	li	a0,0
  if (pf)
    80004b86:	c091                	beqz	s1,80004b8a <argfd+0x44>
    *pf = f;
    80004b88:	e09c                	sd	a5,0(s1)
}
    80004b8a:	70a2                	ld	ra,40(sp)
    80004b8c:	7402                	ld	s0,32(sp)
    80004b8e:	64e2                	ld	s1,24(sp)
    80004b90:	6942                	ld	s2,16(sp)
    80004b92:	6145                	addi	sp,sp,48
    80004b94:	8082                	ret
    return -1;
    80004b96:	557d                	li	a0,-1
    80004b98:	bfcd                	j	80004b8a <argfd+0x44>
    80004b9a:	557d                	li	a0,-1
    80004b9c:	b7fd                	j	80004b8a <argfd+0x44>

0000000080004b9e <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004b9e:	1101                	addi	sp,sp,-32
    80004ba0:	ec06                	sd	ra,24(sp)
    80004ba2:	e822                	sd	s0,16(sp)
    80004ba4:	e426                	sd	s1,8(sp)
    80004ba6:	1000                	addi	s0,sp,32
    80004ba8:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004baa:	d39fc0ef          	jal	800018e2 <myproc>
    80004bae:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    80004bb0:	0d050793          	addi	a5,a0,208
    80004bb4:	4501                	li	a0,0
    80004bb6:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80004bb8:	6398                	ld	a4,0(a5)
    80004bba:	cb19                	beqz	a4,80004bd0 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80004bbc:	2505                	addiw	a0,a0,1
    80004bbe:	07a1                	addi	a5,a5,8
    80004bc0:	fed51ce3          	bne	a0,a3,80004bb8 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004bc4:	557d                	li	a0,-1
}
    80004bc6:	60e2                	ld	ra,24(sp)
    80004bc8:	6442                	ld	s0,16(sp)
    80004bca:	64a2                	ld	s1,8(sp)
    80004bcc:	6105                	addi	sp,sp,32
    80004bce:	8082                	ret
      p->ofile[fd] = f;
    80004bd0:	01a50793          	addi	a5,a0,26
    80004bd4:	078e                	slli	a5,a5,0x3
    80004bd6:	963e                	add	a2,a2,a5
    80004bd8:	e204                	sd	s1,0(a2)
      return fd;
    80004bda:	b7f5                	j	80004bc6 <fdalloc+0x28>

0000000080004bdc <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    80004bdc:	715d                	addi	sp,sp,-80
    80004bde:	e486                	sd	ra,72(sp)
    80004be0:	e0a2                	sd	s0,64(sp)
    80004be2:	fc26                	sd	s1,56(sp)
    80004be4:	f84a                	sd	s2,48(sp)
    80004be6:	f44e                	sd	s3,40(sp)
    80004be8:	f052                	sd	s4,32(sp)
    80004bea:	ec56                	sd	s5,24(sp)
    80004bec:	0880                	addi	s0,sp,80
    80004bee:	892e                	mv	s2,a1
    80004bf0:	89b2                	mv	s3,a2
    80004bf2:	8a36                	mv	s4,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    80004bf4:	fb040593          	addi	a1,s0,-80
    80004bf8:	f2dfe0ef          	jal	80003b24 <nameiparent>
    80004bfc:	8aaa                	mv	s5,a0
    80004bfe:	cd45                	beqz	a0,80004cb6 <create+0xda>
    return 0;

  ilock(dp);
    80004c00:	e94fe0ef          	jal	80003294 <ilock>

  if (dp->nlink == 0) {
    80004c04:	04aa9783          	lh	a5,74(s5) # fffffffffffff04a <end+0xffffffff7ffdb982>
    80004c08:	cf8d                	beqz	a5,80004c42 <create+0x66>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80004c0a:	4705                	li	a4,1
    80004c0c:	04e91563          	bne	s2,a4,80004c56 <create+0x7a>
    80004c10:	6721                	lui	a4,0x8
    80004c12:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80004c14:	02e78c63          	beq	a5,a4,80004c4c <create+0x70>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004c18:	4601                	li	a2,0
    80004c1a:	fb040593          	addi	a1,s0,-80
    80004c1e:	8556                	mv	a0,s5
    80004c20:	c73fe0ef          	jal	80003892 <dirlookup>
    80004c24:	84aa                	mv	s1,a0
    80004c26:	e951                	bnez	a0,80004cba <create+0xde>
      return ip;
    iunlockput(ip);
    return 0;
  }

  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004c28:	85ca                	mv	a1,s2
    80004c2a:	000aa503          	lw	a0,0(s5)
    80004c2e:	cf6fe0ef          	jal	80003124 <ialloc>
    80004c32:	84aa                	mv	s1,a0
    80004c34:	0c051e63          	bnez	a0,80004d10 <create+0x134>
    iunlockput(dp);
    80004c38:	8556                	mv	a0,s5
    80004c3a:	8adfe0ef          	jal	800034e6 <iunlockput>
    return 0;
    80004c3e:	4481                	li	s1,0
    80004c40:	a0a1                	j	80004c88 <create+0xac>
    iunlockput(dp);
    80004c42:	8556                	mv	a0,s5
    80004c44:	8a3fe0ef          	jal	800034e6 <iunlockput>
    return 0;
    80004c48:	4481                	li	s1,0
    80004c4a:	a83d                	j	80004c88 <create+0xac>
    iunlockput(dp);
    80004c4c:	8556                	mv	a0,s5
    80004c4e:	899fe0ef          	jal	800034e6 <iunlockput>
    return 0;
    80004c52:	4481                	li	s1,0
    80004c54:	a815                	j	80004c88 <create+0xac>
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004c56:	4601                	li	a2,0
    80004c58:	fb040593          	addi	a1,s0,-80
    80004c5c:	8556                	mv	a0,s5
    80004c5e:	c35fe0ef          	jal	80003892 <dirlookup>
    80004c62:	84aa                	mv	s1,a0
    80004c64:	c535                	beqz	a0,80004cd0 <create+0xf4>
    iunlockput(dp);
    80004c66:	8556                	mv	a0,s5
    80004c68:	87ffe0ef          	jal	800034e6 <iunlockput>
    ilock(ip);
    80004c6c:	8526                	mv	a0,s1
    80004c6e:	e26fe0ef          	jal	80003294 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004c72:	4789                	li	a5,2
    80004c74:	04f91963          	bne	s2,a5,80004cc6 <create+0xea>
    80004c78:	0444d783          	lhu	a5,68(s1)
    80004c7c:	37f9                	addiw	a5,a5,-2
    80004c7e:	17c2                	slli	a5,a5,0x30
    80004c80:	93c1                	srli	a5,a5,0x30
    80004c82:	4705                	li	a4,1
    80004c84:	04f76163          	bltu	a4,a5,80004cc6 <create+0xea>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004c88:	8526                	mv	a0,s1
    80004c8a:	60a6                	ld	ra,72(sp)
    80004c8c:	6406                	ld	s0,64(sp)
    80004c8e:	74e2                	ld	s1,56(sp)
    80004c90:	7942                	ld	s2,48(sp)
    80004c92:	79a2                	ld	s3,40(sp)
    80004c94:	7a02                	ld	s4,32(sp)
    80004c96:	6ae2                	ld	s5,24(sp)
    80004c98:	6161                	addi	sp,sp,80
    80004c9a:	8082                	ret
  ip->nlink = 0;
    80004c9c:	04049523          	sh	zero,74(s1)
  iupdate(ip);
    80004ca0:	8526                	mv	a0,s1
    80004ca2:	d3efe0ef          	jal	800031e0 <iupdate>
  iunlockput(ip);
    80004ca6:	8526                	mv	a0,s1
    80004ca8:	83ffe0ef          	jal	800034e6 <iunlockput>
  iunlockput(dp);
    80004cac:	8556                	mv	a0,s5
    80004cae:	839fe0ef          	jal	800034e6 <iunlockput>
  return 0;
    80004cb2:	4481                	li	s1,0
    80004cb4:	bfd1                	j	80004c88 <create+0xac>
    return 0;
    80004cb6:	84aa                	mv	s1,a0
    80004cb8:	bfc1                	j	80004c88 <create+0xac>
    iunlockput(dp);
    80004cba:	8556                	mv	a0,s5
    80004cbc:	82bfe0ef          	jal	800034e6 <iunlockput>
    ilock(ip);
    80004cc0:	8526                	mv	a0,s1
    80004cc2:	dd2fe0ef          	jal	80003294 <ilock>
    iunlockput(ip);
    80004cc6:	8526                	mv	a0,s1
    80004cc8:	81ffe0ef          	jal	800034e6 <iunlockput>
    return 0;
    80004ccc:	4481                	li	s1,0
    80004cce:	bf6d                	j	80004c88 <create+0xac>
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004cd0:	85ca                	mv	a1,s2
    80004cd2:	000aa503          	lw	a0,0(s5)
    80004cd6:	c4efe0ef          	jal	80003124 <ialloc>
    80004cda:	84aa                	mv	s1,a0
    80004cdc:	dd31                	beqz	a0,80004c38 <create+0x5c>
  ilock(ip);
    80004cde:	8526                	mv	a0,s1
    80004ce0:	db4fe0ef          	jal	80003294 <ilock>
  ip->major = major;
    80004ce4:	05349323          	sh	s3,70(s1)
  ip->minor = minor;
    80004ce8:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    80004cec:	4785                	li	a5,1
    80004cee:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004cf2:	8526                	mv	a0,s1
    80004cf4:	cecfe0ef          	jal	800031e0 <iupdate>
  if (dirlink(dp, name, ip->inum) < 0)
    80004cf8:	40d0                	lw	a2,4(s1)
    80004cfa:	fb040593          	addi	a1,s0,-80
    80004cfe:	8556                	mv	a0,s5
    80004d00:	d71fe0ef          	jal	80003a70 <dirlink>
    80004d04:	f8054ce3          	bltz	a0,80004c9c <create+0xc0>
  iunlockput(dp);
    80004d08:	8556                	mv	a0,s5
    80004d0a:	fdcfe0ef          	jal	800034e6 <iunlockput>
  return ip;
    80004d0e:	bfad                	j	80004c88 <create+0xac>
  ilock(ip);
    80004d10:	8526                	mv	a0,s1
    80004d12:	d82fe0ef          	jal	80003294 <ilock>
  ip->major = major;
    80004d16:	05349323          	sh	s3,70(s1)
  ip->minor = minor;
    80004d1a:	05449423          	sh	s4,72(s1)
  ip->nlink = 1;
    80004d1e:	4785                	li	a5,1
    80004d20:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004d24:	8526                	mv	a0,s1
    80004d26:	cbafe0ef          	jal	800031e0 <iupdate>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004d2a:	40d0                	lw	a2,4(s1)
    80004d2c:	00003597          	auipc	a1,0x3
    80004d30:	97458593          	addi	a1,a1,-1676 # 800076a0 <etext+0x6a0>
    80004d34:	8526                	mv	a0,s1
    80004d36:	d3bfe0ef          	jal	80003a70 <dirlink>
    80004d3a:	f60541e3          	bltz	a0,80004c9c <create+0xc0>
    80004d3e:	004aa603          	lw	a2,4(s5)
    80004d42:	00003597          	auipc	a1,0x3
    80004d46:	95658593          	addi	a1,a1,-1706 # 80007698 <etext+0x698>
    80004d4a:	8526                	mv	a0,s1
    80004d4c:	d25fe0ef          	jal	80003a70 <dirlink>
    80004d50:	f40546e3          	bltz	a0,80004c9c <create+0xc0>
  if (dirlink(dp, name, ip->inum) < 0)
    80004d54:	40d0                	lw	a2,4(s1)
    80004d56:	fb040593          	addi	a1,s0,-80
    80004d5a:	8556                	mv	a0,s5
    80004d5c:	d15fe0ef          	jal	80003a70 <dirlink>
    80004d60:	f2054ee3          	bltz	a0,80004c9c <create+0xc0>
    dp->nlink++; // for ".."
    80004d64:	04aad783          	lhu	a5,74(s5)
    80004d68:	2785                	addiw	a5,a5,1
    80004d6a:	04fa9523          	sh	a5,74(s5)
    iupdate(dp);
    80004d6e:	8556                	mv	a0,s5
    80004d70:	c70fe0ef          	jal	800031e0 <iupdate>
    80004d74:	bf51                	j	80004d08 <create+0x12c>

0000000080004d76 <sys_dup>:
{
    80004d76:	7179                	addi	sp,sp,-48
    80004d78:	f406                	sd	ra,40(sp)
    80004d7a:	f022                	sd	s0,32(sp)
    80004d7c:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80004d7e:	fd840613          	addi	a2,s0,-40
    80004d82:	4581                	li	a1,0
    80004d84:	4501                	li	a0,0
    80004d86:	dc1ff0ef          	jal	80004b46 <argfd>
    return -1;
    80004d8a:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80004d8c:	02054363          	bltz	a0,80004db2 <sys_dup+0x3c>
    80004d90:	ec26                	sd	s1,24(sp)
    80004d92:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    80004d94:	fd843903          	ld	s2,-40(s0)
    80004d98:	854a                	mv	a0,s2
    80004d9a:	e05ff0ef          	jal	80004b9e <fdalloc>
    80004d9e:	84aa                	mv	s1,a0
    return -1;
    80004da0:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    80004da2:	00054d63          	bltz	a0,80004dbc <sys_dup+0x46>
  filedup(f);
    80004da6:	854a                	mv	a0,s2
    80004da8:	b9cff0ef          	jal	80004144 <filedup>
  return fd;
    80004dac:	87a6                	mv	a5,s1
    80004dae:	64e2                	ld	s1,24(sp)
    80004db0:	6942                	ld	s2,16(sp)
}
    80004db2:	853e                	mv	a0,a5
    80004db4:	70a2                	ld	ra,40(sp)
    80004db6:	7402                	ld	s0,32(sp)
    80004db8:	6145                	addi	sp,sp,48
    80004dba:	8082                	ret
    80004dbc:	64e2                	ld	s1,24(sp)
    80004dbe:	6942                	ld	s2,16(sp)
    80004dc0:	bfcd                	j	80004db2 <sys_dup+0x3c>

0000000080004dc2 <sys_read>:
{
    80004dc2:	7179                	addi	sp,sp,-48
    80004dc4:	f406                	sd	ra,40(sp)
    80004dc6:	f022                	sd	s0,32(sp)
    80004dc8:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004dca:	fd840593          	addi	a1,s0,-40
    80004dce:	4505                	li	a0,1
    80004dd0:	a75fd0ef          	jal	80002844 <argaddr>
  argint(2, &n);
    80004dd4:	fe440593          	addi	a1,s0,-28
    80004dd8:	4509                	li	a0,2
    80004dda:	a4ffd0ef          	jal	80002828 <argint>
  if (argfd(0, 0, &f) < 0)
    80004dde:	fe840613          	addi	a2,s0,-24
    80004de2:	4581                	li	a1,0
    80004de4:	4501                	li	a0,0
    80004de6:	d61ff0ef          	jal	80004b46 <argfd>
    80004dea:	87aa                	mv	a5,a0
    return -1;
    80004dec:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004dee:	0007ca63          	bltz	a5,80004e02 <sys_read+0x40>
  return fileread(f, p, n);
    80004df2:	fe442603          	lw	a2,-28(s0)
    80004df6:	fd843583          	ld	a1,-40(s0)
    80004dfa:	fe843503          	ld	a0,-24(s0)
    80004dfe:	cbcff0ef          	jal	800042ba <fileread>
}
    80004e02:	70a2                	ld	ra,40(sp)
    80004e04:	7402                	ld	s0,32(sp)
    80004e06:	6145                	addi	sp,sp,48
    80004e08:	8082                	ret

0000000080004e0a <sys_write>:
{
    80004e0a:	7179                	addi	sp,sp,-48
    80004e0c:	f406                	sd	ra,40(sp)
    80004e0e:	f022                	sd	s0,32(sp)
    80004e10:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004e12:	fd840593          	addi	a1,s0,-40
    80004e16:	4505                	li	a0,1
    80004e18:	a2dfd0ef          	jal	80002844 <argaddr>
  argint(2, &n);
    80004e1c:	fe440593          	addi	a1,s0,-28
    80004e20:	4509                	li	a0,2
    80004e22:	a07fd0ef          	jal	80002828 <argint>
  if (argfd(0, 0, &f) < 0)
    80004e26:	fe840613          	addi	a2,s0,-24
    80004e2a:	4581                	li	a1,0
    80004e2c:	4501                	li	a0,0
    80004e2e:	d19ff0ef          	jal	80004b46 <argfd>
    80004e32:	87aa                	mv	a5,a0
    return -1;
    80004e34:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004e36:	0007ca63          	bltz	a5,80004e4a <sys_write+0x40>
  return filewrite(f, p, n);
    80004e3a:	fe442603          	lw	a2,-28(s0)
    80004e3e:	fd843583          	ld	a1,-40(s0)
    80004e42:	fe843503          	ld	a0,-24(s0)
    80004e46:	d3eff0ef          	jal	80004384 <filewrite>
}
    80004e4a:	70a2                	ld	ra,40(sp)
    80004e4c:	7402                	ld	s0,32(sp)
    80004e4e:	6145                	addi	sp,sp,48
    80004e50:	8082                	ret

0000000080004e52 <sys_close>:
{
    80004e52:	1101                	addi	sp,sp,-32
    80004e54:	ec06                	sd	ra,24(sp)
    80004e56:	e822                	sd	s0,16(sp)
    80004e58:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    80004e5a:	fe040613          	addi	a2,s0,-32
    80004e5e:	fec40593          	addi	a1,s0,-20
    80004e62:	4501                	li	a0,0
    80004e64:	ce3ff0ef          	jal	80004b46 <argfd>
    return -1;
    80004e68:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    80004e6a:	02054063          	bltz	a0,80004e8a <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004e6e:	a75fc0ef          	jal	800018e2 <myproc>
    80004e72:	fec42783          	lw	a5,-20(s0)
    80004e76:	07e9                	addi	a5,a5,26
    80004e78:	078e                	slli	a5,a5,0x3
    80004e7a:	953e                	add	a0,a0,a5
    80004e7c:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004e80:	fe043503          	ld	a0,-32(s0)
    80004e84:	b06ff0ef          	jal	8000418a <fileclose>
  return 0;
    80004e88:	4781                	li	a5,0
}
    80004e8a:	853e                	mv	a0,a5
    80004e8c:	60e2                	ld	ra,24(sp)
    80004e8e:	6442                	ld	s0,16(sp)
    80004e90:	6105                	addi	sp,sp,32
    80004e92:	8082                	ret

0000000080004e94 <sys_fstat>:
{
    80004e94:	1101                	addi	sp,sp,-32
    80004e96:	ec06                	sd	ra,24(sp)
    80004e98:	e822                	sd	s0,16(sp)
    80004e9a:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004e9c:	fe040593          	addi	a1,s0,-32
    80004ea0:	4505                	li	a0,1
    80004ea2:	9a3fd0ef          	jal	80002844 <argaddr>
  if (argfd(0, 0, &f) < 0)
    80004ea6:	fe840613          	addi	a2,s0,-24
    80004eaa:	4581                	li	a1,0
    80004eac:	4501                	li	a0,0
    80004eae:	c99ff0ef          	jal	80004b46 <argfd>
    80004eb2:	87aa                	mv	a5,a0
    return -1;
    80004eb4:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004eb6:	0007c863          	bltz	a5,80004ec6 <sys_fstat+0x32>
  return filestat(f, st);
    80004eba:	fe043583          	ld	a1,-32(s0)
    80004ebe:	fe843503          	ld	a0,-24(s0)
    80004ec2:	b8aff0ef          	jal	8000424c <filestat>
}
    80004ec6:	60e2                	ld	ra,24(sp)
    80004ec8:	6442                	ld	s0,16(sp)
    80004eca:	6105                	addi	sp,sp,32
    80004ecc:	8082                	ret

0000000080004ece <sys_link>:
{
    80004ece:	7169                	addi	sp,sp,-304
    80004ed0:	f606                	sd	ra,296(sp)
    80004ed2:	f222                	sd	s0,288(sp)
    80004ed4:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004ed6:	08000613          	li	a2,128
    80004eda:	ed040593          	addi	a1,s0,-304
    80004ede:	4501                	li	a0,0
    80004ee0:	981fd0ef          	jal	80002860 <argstr>
    return -1;
    80004ee4:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004ee6:	10054163          	bltz	a0,80004fe8 <sys_link+0x11a>
    80004eea:	08000613          	li	a2,128
    80004eee:	f5040593          	addi	a1,s0,-176
    80004ef2:	4505                	li	a0,1
    80004ef4:	96dfd0ef          	jal	80002860 <argstr>
    return -1;
    80004ef8:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004efa:	0e054763          	bltz	a0,80004fe8 <sys_link+0x11a>
    80004efe:	ee26                	sd	s1,280(sp)
  begin_op();
    80004f00:	ddffe0ef          	jal	80003cde <begin_op>
  if ((ip = namei(old)) == 0) {
    80004f04:	ed040513          	addi	a0,s0,-304
    80004f08:	c03fe0ef          	jal	80003b0a <namei>
    80004f0c:	84aa                	mv	s1,a0
    80004f0e:	cd35                	beqz	a0,80004f8a <sys_link+0xbc>
  ilock(ip);
    80004f10:	b84fe0ef          	jal	80003294 <ilock>
  if (ip->type == T_DIR) {
    80004f14:	04449703          	lh	a4,68(s1)
    80004f18:	4785                	li	a5,1
    80004f1a:	06f70d63          	beq	a4,a5,80004f94 <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    80004f1e:	04a49783          	lh	a5,74(s1)
    80004f22:	6721                	lui	a4,0x8
    80004f24:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    80004f26:	06e78f63          	beq	a5,a4,80004fa4 <sys_link+0xd6>
    80004f2a:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004f2c:	2785                	addiw	a5,a5,1
    80004f2e:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004f32:	8526                	mv	a0,s1
    80004f34:	aacfe0ef          	jal	800031e0 <iupdate>
  iunlock(ip);
    80004f38:	8526                	mv	a0,s1
    80004f3a:	c08fe0ef          	jal	80003342 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    80004f3e:	fd040593          	addi	a1,s0,-48
    80004f42:	f5040513          	addi	a0,s0,-176
    80004f46:	bdffe0ef          	jal	80003b24 <nameiparent>
    80004f4a:	892a                	mv	s2,a0
    80004f4c:	c93d                	beqz	a0,80004fc2 <sys_link+0xf4>
  ilock(dp);
    80004f4e:	b46fe0ef          	jal	80003294 <ilock>
  if (dp->nlink == 0) {
    80004f52:	04a91783          	lh	a5,74(s2)
    80004f56:	cfb9                	beqz	a5,80004fb4 <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    80004f58:	00092703          	lw	a4,0(s2)
    80004f5c:	409c                	lw	a5,0(s1)
    80004f5e:	04f71f63          	bne	a4,a5,80004fbc <sys_link+0xee>
    80004f62:	40d0                	lw	a2,4(s1)
    80004f64:	fd040593          	addi	a1,s0,-48
    80004f68:	854a                	mv	a0,s2
    80004f6a:	b07fe0ef          	jal	80003a70 <dirlink>
    80004f6e:	04054763          	bltz	a0,80004fbc <sys_link+0xee>
  iunlockput(dp);
    80004f72:	854a                	mv	a0,s2
    80004f74:	d72fe0ef          	jal	800034e6 <iunlockput>
  iput(ip);
    80004f78:	8526                	mv	a0,s1
    80004f7a:	c9cfe0ef          	jal	80003416 <iput>
  end_op();
    80004f7e:	de7fe0ef          	jal	80003d64 <end_op>
  return 0;
    80004f82:	4781                	li	a5,0
    80004f84:	64f2                	ld	s1,280(sp)
    80004f86:	6952                	ld	s2,272(sp)
    80004f88:	a085                	j	80004fe8 <sys_link+0x11a>
    end_op();
    80004f8a:	ddbfe0ef          	jal	80003d64 <end_op>
    return -1;
    80004f8e:	57fd                	li	a5,-1
    80004f90:	64f2                	ld	s1,280(sp)
    80004f92:	a899                	j	80004fe8 <sys_link+0x11a>
    iunlockput(ip);
    80004f94:	8526                	mv	a0,s1
    80004f96:	d50fe0ef          	jal	800034e6 <iunlockput>
    end_op();
    80004f9a:	dcbfe0ef          	jal	80003d64 <end_op>
    return -1;
    80004f9e:	57fd                	li	a5,-1
    80004fa0:	64f2                	ld	s1,280(sp)
    80004fa2:	a099                	j	80004fe8 <sys_link+0x11a>
    iunlockput(ip);
    80004fa4:	8526                	mv	a0,s1
    80004fa6:	d40fe0ef          	jal	800034e6 <iunlockput>
    end_op();
    80004faa:	dbbfe0ef          	jal	80003d64 <end_op>
    return -1;
    80004fae:	57fd                	li	a5,-1
    80004fb0:	64f2                	ld	s1,280(sp)
    80004fb2:	a81d                	j	80004fe8 <sys_link+0x11a>
    iunlockput(dp);
    80004fb4:	854a                	mv	a0,s2
    80004fb6:	d30fe0ef          	jal	800034e6 <iunlockput>
    goto bad;
    80004fba:	a021                	j	80004fc2 <sys_link+0xf4>
    iunlockput(dp);
    80004fbc:	854a                	mv	a0,s2
    80004fbe:	d28fe0ef          	jal	800034e6 <iunlockput>
  ilock(ip);
    80004fc2:	8526                	mv	a0,s1
    80004fc4:	ad0fe0ef          	jal	80003294 <ilock>
  ip->nlink--;
    80004fc8:	04a4d783          	lhu	a5,74(s1)
    80004fcc:	37fd                	addiw	a5,a5,-1
    80004fce:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004fd2:	8526                	mv	a0,s1
    80004fd4:	a0cfe0ef          	jal	800031e0 <iupdate>
  iunlockput(ip);
    80004fd8:	8526                	mv	a0,s1
    80004fda:	d0cfe0ef          	jal	800034e6 <iunlockput>
  end_op();
    80004fde:	d87fe0ef          	jal	80003d64 <end_op>
  return -1;
    80004fe2:	57fd                	li	a5,-1
    80004fe4:	64f2                	ld	s1,280(sp)
    80004fe6:	6952                	ld	s2,272(sp)
}
    80004fe8:	853e                	mv	a0,a5
    80004fea:	70b2                	ld	ra,296(sp)
    80004fec:	7412                	ld	s0,288(sp)
    80004fee:	6155                	addi	sp,sp,304
    80004ff0:	8082                	ret

0000000080004ff2 <sys_unlink>:
{
    80004ff2:	7151                	addi	sp,sp,-240
    80004ff4:	f586                	sd	ra,232(sp)
    80004ff6:	f1a2                	sd	s0,224(sp)
    80004ff8:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80004ffa:	08000613          	li	a2,128
    80004ffe:	f3040593          	addi	a1,s0,-208
    80005002:	4501                	li	a0,0
    80005004:	85dfd0ef          	jal	80002860 <argstr>
    80005008:	16054063          	bltz	a0,80005168 <sys_unlink+0x176>
    8000500c:	eda6                	sd	s1,216(sp)
  begin_op();
    8000500e:	cd1fe0ef          	jal	80003cde <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    80005012:	fb040593          	addi	a1,s0,-80
    80005016:	f3040513          	addi	a0,s0,-208
    8000501a:	b0bfe0ef          	jal	80003b24 <nameiparent>
    8000501e:	84aa                	mv	s1,a0
    80005020:	c945                	beqz	a0,800050d0 <sys_unlink+0xde>
  ilock(dp);
    80005022:	a72fe0ef          	jal	80003294 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005026:	00002597          	auipc	a1,0x2
    8000502a:	67a58593          	addi	a1,a1,1658 # 800076a0 <etext+0x6a0>
    8000502e:	fb040513          	addi	a0,s0,-80
    80005032:	84bfe0ef          	jal	8000387c <namecmp>
    80005036:	10050e63          	beqz	a0,80005152 <sys_unlink+0x160>
    8000503a:	00002597          	auipc	a1,0x2
    8000503e:	65e58593          	addi	a1,a1,1630 # 80007698 <etext+0x698>
    80005042:	fb040513          	addi	a0,s0,-80
    80005046:	837fe0ef          	jal	8000387c <namecmp>
    8000504a:	10050463          	beqz	a0,80005152 <sys_unlink+0x160>
    8000504e:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80005050:	f2c40613          	addi	a2,s0,-212
    80005054:	fb040593          	addi	a1,s0,-80
    80005058:	8526                	mv	a0,s1
    8000505a:	839fe0ef          	jal	80003892 <dirlookup>
    8000505e:	892a                	mv	s2,a0
    80005060:	0e050863          	beqz	a0,80005150 <sys_unlink+0x15e>
  ilock(ip);
    80005064:	a30fe0ef          	jal	80003294 <ilock>
  if (ip->nlink < 1)
    80005068:	04a91783          	lh	a5,74(s2)
    8000506c:	06f05763          	blez	a5,800050da <sys_unlink+0xe8>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    80005070:	04491703          	lh	a4,68(s2)
    80005074:	4785                	li	a5,1
    80005076:	06f70963          	beq	a4,a5,800050e8 <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    8000507a:	4641                	li	a2,16
    8000507c:	4581                	li	a1,0
    8000507e:	fc040513          	addi	a0,s0,-64
    80005082:	c13fb0ef          	jal	80000c94 <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005086:	4741                	li	a4,16
    80005088:	f2c42683          	lw	a3,-212(s0)
    8000508c:	fc040613          	addi	a2,s0,-64
    80005090:	4581                	li	a1,0
    80005092:	8526                	mv	a0,s1
    80005094:	ed4fe0ef          	jal	80003768 <writei>
    80005098:	47c1                	li	a5,16
    8000509a:	08f51b63          	bne	a0,a5,80005130 <sys_unlink+0x13e>
  if (ip->type == T_DIR) {
    8000509e:	04491703          	lh	a4,68(s2)
    800050a2:	4785                	li	a5,1
    800050a4:	08f70d63          	beq	a4,a5,8000513e <sys_unlink+0x14c>
  iunlockput(dp);
    800050a8:	8526                	mv	a0,s1
    800050aa:	c3cfe0ef          	jal	800034e6 <iunlockput>
  ip->nlink--;
    800050ae:	04a95783          	lhu	a5,74(s2)
    800050b2:	37fd                	addiw	a5,a5,-1
    800050b4:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    800050b8:	854a                	mv	a0,s2
    800050ba:	926fe0ef          	jal	800031e0 <iupdate>
  iunlockput(ip);
    800050be:	854a                	mv	a0,s2
    800050c0:	c26fe0ef          	jal	800034e6 <iunlockput>
  end_op();
    800050c4:	ca1fe0ef          	jal	80003d64 <end_op>
  return 0;
    800050c8:	4501                	li	a0,0
    800050ca:	64ee                	ld	s1,216(sp)
    800050cc:	694e                	ld	s2,208(sp)
    800050ce:	a849                	j	80005160 <sys_unlink+0x16e>
    end_op();
    800050d0:	c95fe0ef          	jal	80003d64 <end_op>
    return -1;
    800050d4:	557d                	li	a0,-1
    800050d6:	64ee                	ld	s1,216(sp)
    800050d8:	a061                	j	80005160 <sys_unlink+0x16e>
    800050da:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    800050dc:	00002517          	auipc	a0,0x2
    800050e0:	5cc50513          	addi	a0,a0,1484 # 800076a8 <etext+0x6a8>
    800050e4:	f0cfb0ef          	jal	800007f0 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800050e8:	04c92703          	lw	a4,76(s2)
    800050ec:	02000793          	li	a5,32
    800050f0:	f8e7f5e3          	bgeu	a5,a4,8000507a <sys_unlink+0x88>
    800050f4:	e5ce                	sd	s3,200(sp)
    800050f6:	02000993          	li	s3,32
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800050fa:	4741                	li	a4,16
    800050fc:	86ce                	mv	a3,s3
    800050fe:	f1840613          	addi	a2,s0,-232
    80005102:	4581                	li	a1,0
    80005104:	854a                	mv	a0,s2
    80005106:	d66fe0ef          	jal	8000366c <readi>
    8000510a:	47c1                	li	a5,16
    8000510c:	00f51c63          	bne	a0,a5,80005124 <sys_unlink+0x132>
    if (de.inum != 0)
    80005110:	f1845783          	lhu	a5,-232(s0)
    80005114:	efa1                	bnez	a5,8000516c <sys_unlink+0x17a>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80005116:	29c1                	addiw	s3,s3,16
    80005118:	04c92783          	lw	a5,76(s2)
    8000511c:	fcf9efe3          	bltu	s3,a5,800050fa <sys_unlink+0x108>
    80005120:	69ae                	ld	s3,200(sp)
    80005122:	bfa1                	j	8000507a <sys_unlink+0x88>
      panic("isdirempty: readi");
    80005124:	00002517          	auipc	a0,0x2
    80005128:	59c50513          	addi	a0,a0,1436 # 800076c0 <etext+0x6c0>
    8000512c:	ec4fb0ef          	jal	800007f0 <panic>
    80005130:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    80005132:	00002517          	auipc	a0,0x2
    80005136:	5a650513          	addi	a0,a0,1446 # 800076d8 <etext+0x6d8>
    8000513a:	eb6fb0ef          	jal	800007f0 <panic>
    dp->nlink--;
    8000513e:	04a4d783          	lhu	a5,74(s1)
    80005142:	37fd                	addiw	a5,a5,-1
    80005144:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005148:	8526                	mv	a0,s1
    8000514a:	896fe0ef          	jal	800031e0 <iupdate>
    8000514e:	bfa9                	j	800050a8 <sys_unlink+0xb6>
    80005150:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005152:	8526                	mv	a0,s1
    80005154:	b92fe0ef          	jal	800034e6 <iunlockput>
  end_op();
    80005158:	c0dfe0ef          	jal	80003d64 <end_op>
  return -1;
    8000515c:	557d                	li	a0,-1
    8000515e:	64ee                	ld	s1,216(sp)
}
    80005160:	70ae                	ld	ra,232(sp)
    80005162:	740e                	ld	s0,224(sp)
    80005164:	616d                	addi	sp,sp,240
    80005166:	8082                	ret
    return -1;
    80005168:	557d                	li	a0,-1
    8000516a:	bfdd                	j	80005160 <sys_unlink+0x16e>
    iunlockput(ip);
    8000516c:	854a                	mv	a0,s2
    8000516e:	b78fe0ef          	jal	800034e6 <iunlockput>
    goto bad;
    80005172:	694e                	ld	s2,208(sp)
    80005174:	69ae                	ld	s3,200(sp)
    80005176:	bff1                	j	80005152 <sys_unlink+0x160>

0000000080005178 <sys_open>:

uint64
sys_open(void)
{
    80005178:	7131                	addi	sp,sp,-192
    8000517a:	fd06                	sd	ra,184(sp)
    8000517c:	f922                	sd	s0,176(sp)
    8000517e:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005180:	f4c40593          	addi	a1,s0,-180
    80005184:	4505                	li	a0,1
    80005186:	ea2fd0ef          	jal	80002828 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    8000518a:	08000613          	li	a2,128
    8000518e:	f5040593          	addi	a1,s0,-176
    80005192:	4501                	li	a0,0
    80005194:	eccfd0ef          	jal	80002860 <argstr>
    80005198:	87aa                	mv	a5,a0
    return -1;
    8000519a:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    8000519c:	0a07c263          	bltz	a5,80005240 <sys_open+0xc8>
    800051a0:	f526                	sd	s1,168(sp)

  begin_op();
    800051a2:	b3dfe0ef          	jal	80003cde <begin_op>

  if (omode & O_CREATE) {
    800051a6:	f4c42783          	lw	a5,-180(s0)
    800051aa:	2007f793          	andi	a5,a5,512
    800051ae:	c3d5                	beqz	a5,80005252 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    800051b0:	4681                	li	a3,0
    800051b2:	4601                	li	a2,0
    800051b4:	4589                	li	a1,2
    800051b6:	f5040513          	addi	a0,s0,-176
    800051ba:	a23ff0ef          	jal	80004bdc <create>
    800051be:	84aa                	mv	s1,a0
    if (ip == 0) {
    800051c0:	c541                	beqz	a0,80005248 <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    800051c2:	04449703          	lh	a4,68(s1)
    800051c6:	478d                	li	a5,3
    800051c8:	00f71763          	bne	a4,a5,800051d6 <sys_open+0x5e>
    800051cc:	0464d703          	lhu	a4,70(s1)
    800051d0:	47a5                	li	a5,9
    800051d2:	0ae7ed63          	bltu	a5,a4,8000528c <sys_open+0x114>
    800051d6:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    800051d8:	f0ffe0ef          	jal	800040e6 <filealloc>
    800051dc:	892a                	mv	s2,a0
    800051de:	c179                	beqz	a0,800052a4 <sys_open+0x12c>
    800051e0:	ed4e                	sd	s3,152(sp)
    800051e2:	9bdff0ef          	jal	80004b9e <fdalloc>
    800051e6:	89aa                	mv	s3,a0
    800051e8:	0a054a63          	bltz	a0,8000529c <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    800051ec:	04449703          	lh	a4,68(s1)
    800051f0:	478d                	li	a5,3
    800051f2:	0cf70263          	beq	a4,a5,800052b6 <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    800051f6:	4789                	li	a5,2
    800051f8:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    800051fc:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005200:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005204:	f4c42783          	lw	a5,-180(s0)
    80005208:	0017c713          	xori	a4,a5,1
    8000520c:	8b05                	andi	a4,a4,1
    8000520e:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005212:	0037f713          	andi	a4,a5,3
    80005216:	00e03733          	snez	a4,a4
    8000521a:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    8000521e:	4007f793          	andi	a5,a5,1024
    80005222:	c791                	beqz	a5,8000522e <sys_open+0xb6>
    80005224:	04449703          	lh	a4,68(s1)
    80005228:	4789                	li	a5,2
    8000522a:	08f70d63          	beq	a4,a5,800052c4 <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    8000522e:	8526                	mv	a0,s1
    80005230:	912fe0ef          	jal	80003342 <iunlock>
  end_op();
    80005234:	b31fe0ef          	jal	80003d64 <end_op>

  return fd;
    80005238:	854e                	mv	a0,s3
    8000523a:	74aa                	ld	s1,168(sp)
    8000523c:	790a                	ld	s2,160(sp)
    8000523e:	69ea                	ld	s3,152(sp)
}
    80005240:	70ea                	ld	ra,184(sp)
    80005242:	744a                	ld	s0,176(sp)
    80005244:	6129                	addi	sp,sp,192
    80005246:	8082                	ret
      end_op();
    80005248:	b1dfe0ef          	jal	80003d64 <end_op>
      return -1;
    8000524c:	557d                	li	a0,-1
    8000524e:	74aa                	ld	s1,168(sp)
    80005250:	bfc5                	j	80005240 <sys_open+0xc8>
    if ((ip = namei(path)) == 0) {
    80005252:	f5040513          	addi	a0,s0,-176
    80005256:	8b5fe0ef          	jal	80003b0a <namei>
    8000525a:	84aa                	mv	s1,a0
    8000525c:	c11d                	beqz	a0,80005282 <sys_open+0x10a>
    ilock(ip);
    8000525e:	836fe0ef          	jal	80003294 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80005262:	04449703          	lh	a4,68(s1)
    80005266:	4785                	li	a5,1
    80005268:	f4f71de3          	bne	a4,a5,800051c2 <sys_open+0x4a>
    8000526c:	f4c42783          	lw	a5,-180(s0)
    80005270:	d3bd                	beqz	a5,800051d6 <sys_open+0x5e>
      iunlockput(ip);
    80005272:	8526                	mv	a0,s1
    80005274:	a72fe0ef          	jal	800034e6 <iunlockput>
      end_op();
    80005278:	aedfe0ef          	jal	80003d64 <end_op>
      return -1;
    8000527c:	557d                	li	a0,-1
    8000527e:	74aa                	ld	s1,168(sp)
    80005280:	b7c1                	j	80005240 <sys_open+0xc8>
      end_op();
    80005282:	ae3fe0ef          	jal	80003d64 <end_op>
      return -1;
    80005286:	557d                	li	a0,-1
    80005288:	74aa                	ld	s1,168(sp)
    8000528a:	bf5d                	j	80005240 <sys_open+0xc8>
    iunlockput(ip);
    8000528c:	8526                	mv	a0,s1
    8000528e:	a58fe0ef          	jal	800034e6 <iunlockput>
    end_op();
    80005292:	ad3fe0ef          	jal	80003d64 <end_op>
    return -1;
    80005296:	557d                	li	a0,-1
    80005298:	74aa                	ld	s1,168(sp)
    8000529a:	b75d                	j	80005240 <sys_open+0xc8>
      fileclose(f);
    8000529c:	854a                	mv	a0,s2
    8000529e:	eedfe0ef          	jal	8000418a <fileclose>
    800052a2:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800052a4:	8526                	mv	a0,s1
    800052a6:	a40fe0ef          	jal	800034e6 <iunlockput>
    end_op();
    800052aa:	abbfe0ef          	jal	80003d64 <end_op>
    return -1;
    800052ae:	557d                	li	a0,-1
    800052b0:	74aa                	ld	s1,168(sp)
    800052b2:	790a                	ld	s2,160(sp)
    800052b4:	b771                	j	80005240 <sys_open+0xc8>
    f->type = FD_DEVICE;
    800052b6:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    800052ba:	04649783          	lh	a5,70(s1)
    800052be:	02f91223          	sh	a5,36(s2)
    800052c2:	bf3d                	j	80005200 <sys_open+0x88>
    itrunc(ip);
    800052c4:	8526                	mv	a0,s1
    800052c6:	8bcfe0ef          	jal	80003382 <itrunc>
    800052ca:	b795                	j	8000522e <sys_open+0xb6>

00000000800052cc <sys_mkdir>:

uint64
sys_mkdir(void)
{
    800052cc:	7175                	addi	sp,sp,-144
    800052ce:	e506                	sd	ra,136(sp)
    800052d0:	e122                	sd	s0,128(sp)
    800052d2:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    800052d4:	a0bfe0ef          	jal	80003cde <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    800052d8:	08000613          	li	a2,128
    800052dc:	f7040593          	addi	a1,s0,-144
    800052e0:	4501                	li	a0,0
    800052e2:	d7efd0ef          	jal	80002860 <argstr>
    800052e6:	02054363          	bltz	a0,8000530c <sys_mkdir+0x40>
    800052ea:	4681                	li	a3,0
    800052ec:	4601                	li	a2,0
    800052ee:	4585                	li	a1,1
    800052f0:	f7040513          	addi	a0,s0,-144
    800052f4:	8e9ff0ef          	jal	80004bdc <create>
    800052f8:	c911                	beqz	a0,8000530c <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800052fa:	9ecfe0ef          	jal	800034e6 <iunlockput>
  end_op();
    800052fe:	a67fe0ef          	jal	80003d64 <end_op>
  return 0;
    80005302:	4501                	li	a0,0
}
    80005304:	60aa                	ld	ra,136(sp)
    80005306:	640a                	ld	s0,128(sp)
    80005308:	6149                	addi	sp,sp,144
    8000530a:	8082                	ret
    end_op();
    8000530c:	a59fe0ef          	jal	80003d64 <end_op>
    return -1;
    80005310:	557d                	li	a0,-1
    80005312:	bfcd                	j	80005304 <sys_mkdir+0x38>

0000000080005314 <sys_mknod>:

uint64
sys_mknod(void)
{
    80005314:	7135                	addi	sp,sp,-160
    80005316:	ed06                	sd	ra,152(sp)
    80005318:	e922                	sd	s0,144(sp)
    8000531a:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    8000531c:	9c3fe0ef          	jal	80003cde <begin_op>
  argint(1, &major);
    80005320:	f6c40593          	addi	a1,s0,-148
    80005324:	4505                	li	a0,1
    80005326:	d02fd0ef          	jal	80002828 <argint>
  argint(2, &minor);
    8000532a:	f6840593          	addi	a1,s0,-152
    8000532e:	4509                	li	a0,2
    80005330:	cf8fd0ef          	jal	80002828 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005334:	08000613          	li	a2,128
    80005338:	f7040593          	addi	a1,s0,-144
    8000533c:	4501                	li	a0,0
    8000533e:	d22fd0ef          	jal	80002860 <argstr>
    80005342:	02054563          	bltz	a0,8000536c <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    80005346:	f6841683          	lh	a3,-152(s0)
    8000534a:	f6c41603          	lh	a2,-148(s0)
    8000534e:	458d                	li	a1,3
    80005350:	f7040513          	addi	a0,s0,-144
    80005354:	889ff0ef          	jal	80004bdc <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    80005358:	c911                	beqz	a0,8000536c <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000535a:	98cfe0ef          	jal	800034e6 <iunlockput>
  end_op();
    8000535e:	a07fe0ef          	jal	80003d64 <end_op>
  return 0;
    80005362:	4501                	li	a0,0
}
    80005364:	60ea                	ld	ra,152(sp)
    80005366:	644a                	ld	s0,144(sp)
    80005368:	610d                	addi	sp,sp,160
    8000536a:	8082                	ret
    end_op();
    8000536c:	9f9fe0ef          	jal	80003d64 <end_op>
    return -1;
    80005370:	557d                	li	a0,-1
    80005372:	bfcd                	j	80005364 <sys_mknod+0x50>

0000000080005374 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005374:	7135                	addi	sp,sp,-160
    80005376:	ed06                	sd	ra,152(sp)
    80005378:	e922                	sd	s0,144(sp)
    8000537a:	e14a                	sd	s2,128(sp)
    8000537c:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    8000537e:	d64fc0ef          	jal	800018e2 <myproc>
    80005382:	892a                	mv	s2,a0

  begin_op();
    80005384:	95bfe0ef          	jal	80003cde <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    80005388:	08000613          	li	a2,128
    8000538c:	f6040593          	addi	a1,s0,-160
    80005390:	4501                	li	a0,0
    80005392:	ccefd0ef          	jal	80002860 <argstr>
    80005396:	04054363          	bltz	a0,800053dc <sys_chdir+0x68>
    8000539a:	e526                	sd	s1,136(sp)
    8000539c:	f6040513          	addi	a0,s0,-160
    800053a0:	f6afe0ef          	jal	80003b0a <namei>
    800053a4:	84aa                	mv	s1,a0
    800053a6:	c915                	beqz	a0,800053da <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    800053a8:	eedfd0ef          	jal	80003294 <ilock>
  if (ip->type != T_DIR) {
    800053ac:	04449703          	lh	a4,68(s1)
    800053b0:	4785                	li	a5,1
    800053b2:	02f71963          	bne	a4,a5,800053e4 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    800053b6:	8526                	mv	a0,s1
    800053b8:	f8bfd0ef          	jal	80003342 <iunlock>
  iput(p->cwd);
    800053bc:	15093503          	ld	a0,336(s2)
    800053c0:	856fe0ef          	jal	80003416 <iput>
  end_op();
    800053c4:	9a1fe0ef          	jal	80003d64 <end_op>
  p->cwd = ip;
    800053c8:	14993823          	sd	s1,336(s2)
  return 0;
    800053cc:	4501                	li	a0,0
    800053ce:	64aa                	ld	s1,136(sp)
}
    800053d0:	60ea                	ld	ra,152(sp)
    800053d2:	644a                	ld	s0,144(sp)
    800053d4:	690a                	ld	s2,128(sp)
    800053d6:	610d                	addi	sp,sp,160
    800053d8:	8082                	ret
    800053da:	64aa                	ld	s1,136(sp)
    end_op();
    800053dc:	989fe0ef          	jal	80003d64 <end_op>
    return -1;
    800053e0:	557d                	li	a0,-1
    800053e2:	b7fd                	j	800053d0 <sys_chdir+0x5c>
    iunlockput(ip);
    800053e4:	8526                	mv	a0,s1
    800053e6:	900fe0ef          	jal	800034e6 <iunlockput>
    end_op();
    800053ea:	97bfe0ef          	jal	80003d64 <end_op>
    return -1;
    800053ee:	557d                	li	a0,-1
    800053f0:	64aa                	ld	s1,136(sp)
    800053f2:	bff9                	j	800053d0 <sys_chdir+0x5c>

00000000800053f4 <sys_exec>:

uint64
sys_exec(void)
{
    800053f4:	7121                	addi	sp,sp,-448
    800053f6:	ff06                	sd	ra,440(sp)
    800053f8:	fb22                	sd	s0,432(sp)
    800053fa:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    800053fc:	e4840593          	addi	a1,s0,-440
    80005400:	4505                	li	a0,1
    80005402:	c42fd0ef          	jal	80002844 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    80005406:	08000613          	li	a2,128
    8000540a:	f5040593          	addi	a1,s0,-176
    8000540e:	4501                	li	a0,0
    80005410:	c50fd0ef          	jal	80002860 <argstr>
    80005414:	87aa                	mv	a5,a0
    return -1;
    80005416:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    80005418:	0c07c463          	bltz	a5,800054e0 <sys_exec+0xec>
    8000541c:	f726                	sd	s1,424(sp)
    8000541e:	f34a                	sd	s2,416(sp)
    80005420:	ef4e                	sd	s3,408(sp)
    80005422:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005424:	10000613          	li	a2,256
    80005428:	4581                	li	a1,0
    8000542a:	e5040513          	addi	a0,s0,-432
    8000542e:	867fb0ef          	jal	80000c94 <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    80005432:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    80005436:	89a6                	mv	s3,s1
    80005438:	4901                	li	s2,0
    if (i >= NELEM(argv)) {
    8000543a:	02000a13          	li	s4,32
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    8000543e:	00391513          	slli	a0,s2,0x3
    80005442:	e4040593          	addi	a1,s0,-448
    80005446:	e4843783          	ld	a5,-440(s0)
    8000544a:	953e                	add	a0,a0,a5
    8000544c:	b50fd0ef          	jal	8000279c <fetchaddr>
    80005450:	02054663          	bltz	a0,8000547c <sys_exec+0x88>
      goto bad;
    }
    if (uarg == 0) {
    80005454:	e4043783          	ld	a5,-448(s0)
    80005458:	c3a9                	beqz	a5,8000549a <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    8000545a:	eb0fb0ef          	jal	80000b0a <kalloc>
    8000545e:	85aa                	mv	a1,a0
    80005460:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    80005464:	cd01                	beqz	a0,8000547c <sys_exec+0x88>
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005466:	6605                	lui	a2,0x1
    80005468:	e4043503          	ld	a0,-448(s0)
    8000546c:	b7afd0ef          	jal	800027e6 <fetchstr>
    80005470:	00054663          	bltz	a0,8000547c <sys_exec+0x88>
    if (i >= NELEM(argv)) {
    80005474:	0905                	addi	s2,s2,1
    80005476:	09a1                	addi	s3,s3,8
    80005478:	fd4913e3          	bne	s2,s4,8000543e <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000547c:	f5040913          	addi	s2,s0,-176
    80005480:	6088                	ld	a0,0(s1)
    80005482:	c931                	beqz	a0,800054d6 <sys_exec+0xe2>
    kfree(argv[i]);
    80005484:	da4fb0ef          	jal	80000a28 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005488:	04a1                	addi	s1,s1,8
    8000548a:	ff249be3          	bne	s1,s2,80005480 <sys_exec+0x8c>
  return -1;
    8000548e:	557d                	li	a0,-1
    80005490:	74ba                	ld	s1,424(sp)
    80005492:	791a                	ld	s2,416(sp)
    80005494:	69fa                	ld	s3,408(sp)
    80005496:	6a5a                	ld	s4,400(sp)
    80005498:	a0a1                	j	800054e0 <sys_exec+0xec>
      argv[i] = 0;
    8000549a:	0009079b          	sext.w	a5,s2
    8000549e:	078e                	slli	a5,a5,0x3
    800054a0:	fd078793          	addi	a5,a5,-48
    800054a4:	97a2                	add	a5,a5,s0
    800054a6:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    800054aa:	e5040593          	addi	a1,s0,-432
    800054ae:	f5040513          	addi	a0,s0,-176
    800054b2:	b26ff0ef          	jal	800047d8 <kexec>
    800054b6:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054b8:	f5040993          	addi	s3,s0,-176
    800054bc:	6088                	ld	a0,0(s1)
    800054be:	c511                	beqz	a0,800054ca <sys_exec+0xd6>
    kfree(argv[i]);
    800054c0:	d68fb0ef          	jal	80000a28 <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054c4:	04a1                	addi	s1,s1,8
    800054c6:	ff349be3          	bne	s1,s3,800054bc <sys_exec+0xc8>
  return ret;
    800054ca:	854a                	mv	a0,s2
    800054cc:	74ba                	ld	s1,424(sp)
    800054ce:	791a                	ld	s2,416(sp)
    800054d0:	69fa                	ld	s3,408(sp)
    800054d2:	6a5a                	ld	s4,400(sp)
    800054d4:	a031                	j	800054e0 <sys_exec+0xec>
  return -1;
    800054d6:	557d                	li	a0,-1
    800054d8:	74ba                	ld	s1,424(sp)
    800054da:	791a                	ld	s2,416(sp)
    800054dc:	69fa                	ld	s3,408(sp)
    800054de:	6a5a                	ld	s4,400(sp)
}
    800054e0:	70fa                	ld	ra,440(sp)
    800054e2:	745a                	ld	s0,432(sp)
    800054e4:	6139                	addi	sp,sp,448
    800054e6:	8082                	ret

00000000800054e8 <sys_pipe>:

uint64
sys_pipe(void)
{
    800054e8:	7139                	addi	sp,sp,-64
    800054ea:	fc06                	sd	ra,56(sp)
    800054ec:	f822                	sd	s0,48(sp)
    800054ee:	f426                	sd	s1,40(sp)
    800054f0:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    800054f2:	bf0fc0ef          	jal	800018e2 <myproc>
    800054f6:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    800054f8:	fd840593          	addi	a1,s0,-40
    800054fc:	4501                	li	a0,0
    800054fe:	b46fd0ef          	jal	80002844 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    80005502:	fc840593          	addi	a1,s0,-56
    80005506:	fd040513          	addi	a0,s0,-48
    8000550a:	fadfe0ef          	jal	800044b6 <pipealloc>
    return -1;
    8000550e:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    80005510:	0a054663          	bltz	a0,800055bc <sys_pipe+0xd4>
  fd0 = -1;
    80005514:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    80005518:	fd043503          	ld	a0,-48(s0)
    8000551c:	e82ff0ef          	jal	80004b9e <fdalloc>
    80005520:	fca42223          	sw	a0,-60(s0)
    80005524:	08054363          	bltz	a0,800055aa <sys_pipe+0xc2>
    80005528:	fc843503          	ld	a0,-56(s0)
    8000552c:	e72ff0ef          	jal	80004b9e <fdalloc>
    80005530:	fca42023          	sw	a0,-64(s0)
    80005534:	06054263          	bltz	a0,80005598 <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005538:	4711                	li	a4,4
    8000553a:	fc440693          	addi	a3,s0,-60
    8000553e:	fd843603          	ld	a2,-40(s0)
    80005542:	64ac                	ld	a1,72(s1)
    80005544:	68a8                	ld	a0,80(s1)
    80005546:	fd3fb0ef          	jal	80001518 <copyout>
    8000554a:	00054f63          	bltz	a0,80005568 <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    8000554e:	4711                	li	a4,4
    80005550:	fc040693          	addi	a3,s0,-64
    80005554:	fd843603          	ld	a2,-40(s0)
    80005558:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    8000555a:	64ac                	ld	a1,72(s1)
    8000555c:	68a8                	ld	a0,80(s1)
    8000555e:	fbbfb0ef          	jal	80001518 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005562:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80005564:	04055c63          	bgez	a0,800055bc <sys_pipe+0xd4>
    p->ofile[fd0] = 0;
    80005568:	fc442783          	lw	a5,-60(s0)
    8000556c:	07e9                	addi	a5,a5,26
    8000556e:	078e                	slli	a5,a5,0x3
    80005570:	97a6                	add	a5,a5,s1
    80005572:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005576:	fc042783          	lw	a5,-64(s0)
    8000557a:	07e9                	addi	a5,a5,26
    8000557c:	078e                	slli	a5,a5,0x3
    8000557e:	94be                	add	s1,s1,a5
    80005580:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005584:	fd043503          	ld	a0,-48(s0)
    80005588:	c03fe0ef          	jal	8000418a <fileclose>
    fileclose(wf);
    8000558c:	fc843503          	ld	a0,-56(s0)
    80005590:	bfbfe0ef          	jal	8000418a <fileclose>
    return -1;
    80005594:	57fd                	li	a5,-1
    80005596:	a01d                	j	800055bc <sys_pipe+0xd4>
    if (fd0 >= 0)
    80005598:	fc442783          	lw	a5,-60(s0)
    8000559c:	0007c763          	bltz	a5,800055aa <sys_pipe+0xc2>
      p->ofile[fd0] = 0;
    800055a0:	07e9                	addi	a5,a5,26
    800055a2:	078e                	slli	a5,a5,0x3
    800055a4:	97a6                	add	a5,a5,s1
    800055a6:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800055aa:	fd043503          	ld	a0,-48(s0)
    800055ae:	bddfe0ef          	jal	8000418a <fileclose>
    fileclose(wf);
    800055b2:	fc843503          	ld	a0,-56(s0)
    800055b6:	bd5fe0ef          	jal	8000418a <fileclose>
    return -1;
    800055ba:	57fd                	li	a5,-1
}
    800055bc:	853e                	mv	a0,a5
    800055be:	70e2                	ld	ra,56(sp)
    800055c0:	7442                	ld	s0,48(sp)
    800055c2:	74a2                	ld	s1,40(sp)
    800055c4:	6121                	addi	sp,sp,64
    800055c6:	8082                	ret
	...

00000000800055d0 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    800055d0:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    800055d2:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    800055d4:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    800055d6:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    800055d8:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    800055da:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    800055dc:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    800055de:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    800055e0:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    800055e2:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    800055e4:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    800055e6:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    800055e8:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    800055ea:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    800055ec:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    800055ee:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    800055f0:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    800055f2:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    800055f4:	8b8fd0ef          	jal	800026ac <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    800055f8:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    800055fa:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    800055fc:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    800055fe:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005600:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005602:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005604:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005606:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80005608:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000560a:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000560c:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    8000560e:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005610:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005612:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005614:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005616:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80005618:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000561a:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000561c:	10200073          	sret
	...

000000008000562e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000562e:	1141                	addi	sp,sp,-16
    80005630:	e422                	sd	s0,8(sp)
    80005632:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(volatile uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80005634:	0c0007b7          	lui	a5,0xc000
    80005638:	4705                	li	a4,1
    8000563a:	d798                	sw	a4,40(a5)
  *(volatile uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    8000563c:	0c0007b7          	lui	a5,0xc000
    80005640:	c3d8                	sw	a4,4(a5)
}
    80005642:	6422                	ld	s0,8(sp)
    80005644:	0141                	addi	sp,sp,16
    80005646:	8082                	ret

0000000080005648 <plicinithart>:

void
plicinithart(void)
{
    80005648:	1141                	addi	sp,sp,-16
    8000564a:	e406                	sd	ra,8(sp)
    8000564c:	e022                	sd	s0,0(sp)
    8000564e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005650:	a66fc0ef          	jal	800018b6 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(volatile uint32 *)PLIC_SENABLE(hart) =
    80005654:	0085179b          	slliw	a5,a0,0x8
    80005658:	0c002737          	lui	a4,0xc002
    8000565c:	08070713          	addi	a4,a4,128 # c002080 <_entry-0x73ffdf80>
    80005660:	97ba                	add	a5,a5,a4
    80005662:	40200713          	li	a4,1026
    80005666:	c398                	sw	a4,0(a5)
    (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);

  // set this hart's S-mode priority threshold to 0.
  *(volatile uint32 *)PLIC_SPRIORITY(hart) = 0;
    80005668:	00d5151b          	slliw	a0,a0,0xd
    8000566c:	0c2017b7          	lui	a5,0xc201
    80005670:	953e                	add	a0,a0,a5
    80005672:	00052023          	sw	zero,0(a0)
}
    80005676:	60a2                	ld	ra,8(sp)
    80005678:	6402                	ld	s0,0(sp)
    8000567a:	0141                	addi	sp,sp,16
    8000567c:	8082                	ret

000000008000567e <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000567e:	1141                	addi	sp,sp,-16
    80005680:	e406                	sd	ra,8(sp)
    80005682:	e022                	sd	s0,0(sp)
    80005684:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005686:	a30fc0ef          	jal	800018b6 <cpuid>
  int irq = *(volatile uint32 *)PLIC_SCLAIM(hart);
    8000568a:	00d5151b          	slliw	a0,a0,0xd
    8000568e:	0c2017b7          	lui	a5,0xc201
    80005692:	0791                	addi	a5,a5,4 # c201004 <_entry-0x73dfeffc>
    80005694:	953e                	add	a0,a0,a5
    80005696:	4108                	lw	a0,0(a0)
  return irq;
}
    80005698:	60a2                	ld	ra,8(sp)
    8000569a:	6402                	ld	s0,0(sp)
    8000569c:	0141                	addi	sp,sp,16
    8000569e:	8082                	ret

00000000800056a0 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800056a0:	1101                	addi	sp,sp,-32
    800056a2:	ec06                	sd	ra,24(sp)
    800056a4:	e822                	sd	s0,16(sp)
    800056a6:	e426                	sd	s1,8(sp)
    800056a8:	1000                	addi	s0,sp,32
    800056aa:	84aa                	mv	s1,a0
  int hart = cpuid();
    800056ac:	a0afc0ef          	jal	800018b6 <cpuid>
  *(volatile uint32 *)PLIC_SCLAIM(hart) = irq;
    800056b0:	00d5179b          	slliw	a5,a0,0xd
    800056b4:	0c201737          	lui	a4,0xc201
    800056b8:	0711                	addi	a4,a4,4 # c201004 <_entry-0x73dfeffc>
    800056ba:	97ba                	add	a5,a5,a4
    800056bc:	2481                	sext.w	s1,s1
    800056be:	c384                	sw	s1,0(a5)
}
    800056c0:	60e2                	ld	ra,24(sp)
    800056c2:	6442                	ld	s0,16(sp)
    800056c4:	64a2                	ld	s1,8(sp)
    800056c6:	6105                	addi	sp,sp,32
    800056c8:	8082                	ret

00000000800056ca <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    800056ca:	1141                	addi	sp,sp,-16
    800056cc:	e406                	sd	ra,8(sp)
    800056ce:	e022                	sd	s0,0(sp)
    800056d0:	0800                	addi	s0,sp,16
  if (i >= NUM)
    800056d2:	479d                	li	a5,7
    800056d4:	04a7ca63          	blt	a5,a0,80005728 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    800056d8:	0001e797          	auipc	a5,0x1e
    800056dc:	eb078793          	addi	a5,a5,-336 # 80023588 <disk>
    800056e0:	97aa                	add	a5,a5,a0
    800056e2:	0187c783          	lbu	a5,24(a5)
    800056e6:	e7b9                	bnez	a5,80005734 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    800056e8:	00451693          	slli	a3,a0,0x4
    800056ec:	0001e797          	auipc	a5,0x1e
    800056f0:	e9c78793          	addi	a5,a5,-356 # 80023588 <disk>
    800056f4:	6398                	ld	a4,0(a5)
    800056f6:	9736                	add	a4,a4,a3
    800056f8:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    800056fc:	6398                	ld	a4,0(a5)
    800056fe:	9736                	add	a4,a4,a3
    80005700:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005704:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005708:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    8000570c:	97aa                	add	a5,a5,a0
    8000570e:	4705                	li	a4,1
    80005710:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005714:	0001e517          	auipc	a0,0x1e
    80005718:	e8c50513          	addi	a0,a0,-372 # 800235a0 <disk+0x18>
    8000571c:	843fc0ef          	jal	80001f5e <wakeup>
}
    80005720:	60a2                	ld	ra,8(sp)
    80005722:	6402                	ld	s0,0(sp)
    80005724:	0141                	addi	sp,sp,16
    80005726:	8082                	ret
    panic("free_desc 1");
    80005728:	00002517          	auipc	a0,0x2
    8000572c:	fc050513          	addi	a0,a0,-64 # 800076e8 <etext+0x6e8>
    80005730:	8c0fb0ef          	jal	800007f0 <panic>
    panic("free_desc 2");
    80005734:	00002517          	auipc	a0,0x2
    80005738:	fc450513          	addi	a0,a0,-60 # 800076f8 <etext+0x6f8>
    8000573c:	8b4fb0ef          	jal	800007f0 <panic>

0000000080005740 <virtio_disk_init>:
{
    80005740:	1101                	addi	sp,sp,-32
    80005742:	ec06                	sd	ra,24(sp)
    80005744:	e822                	sd	s0,16(sp)
    80005746:	e426                	sd	s1,8(sp)
    80005748:	e04a                	sd	s2,0(sp)
    8000574a:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    8000574c:	00002597          	auipc	a1,0x2
    80005750:	fbc58593          	addi	a1,a1,-68 # 80007708 <etext+0x708>
    80005754:	0001e517          	auipc	a0,0x1e
    80005758:	f5c50513          	addi	a0,a0,-164 # 800236b0 <disk+0x128>
    8000575c:	bfefb0ef          	jal	80000b5a <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005760:	100017b7          	lui	a5,0x10001
    80005764:	4398                	lw	a4,0(a5)
    80005766:	2701                	sext.w	a4,a4
    80005768:	747277b7          	lui	a5,0x74727
    8000576c:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005770:	18f71063          	bne	a4,a5,800058f0 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005774:	100017b7          	lui	a5,0x10001
    80005778:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    8000577a:	439c                	lw	a5,0(a5)
    8000577c:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000577e:	4709                	li	a4,2
    80005780:	16e79863          	bne	a5,a4,800058f0 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005784:	100017b7          	lui	a5,0x10001
    80005788:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    8000578a:	439c                	lw	a5,0(a5)
    8000578c:	2781                	sext.w	a5,a5
    8000578e:	16e79163          	bne	a5,a4,800058f0 <virtio_disk_init+0x1b0>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80005792:	100017b7          	lui	a5,0x10001
    80005796:	47d8                	lw	a4,12(a5)
    80005798:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000579a:	554d47b7          	lui	a5,0x554d4
    8000579e:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800057a2:	14f71763          	bne	a4,a5,800058f0 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    800057a6:	100017b7          	lui	a5,0x10001
    800057aa:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    800057ae:	4705                	li	a4,1
    800057b0:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800057b2:	470d                	li	a4,3
    800057b4:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    800057b6:	10001737          	lui	a4,0x10001
    800057ba:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    800057bc:	c7ffe737          	lui	a4,0xc7ffe
    800057c0:	55f70713          	addi	a4,a4,1375 # ffffffffc7ffe55f <end+0xffffffff47fdae97>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    800057c4:	8ef9                	and	a3,a3,a4
    800057c6:	10001737          	lui	a4,0x10001
    800057ca:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    800057cc:	472d                	li	a4,11
    800057ce:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800057d0:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    800057d4:	439c                	lw	a5,0(a5)
    800057d6:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    800057da:	8ba1                	andi	a5,a5,8
    800057dc:	12078063          	beqz	a5,800058fc <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    800057e0:	100017b7          	lui	a5,0x10001
    800057e4:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    800057e8:	100017b7          	lui	a5,0x10001
    800057ec:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    800057f0:	439c                	lw	a5,0(a5)
    800057f2:	2781                	sext.w	a5,a5
    800057f4:	10079a63          	bnez	a5,80005908 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    800057f8:	100017b7          	lui	a5,0x10001
    800057fc:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80005800:	439c                	lw	a5,0(a5)
    80005802:	2781                	sext.w	a5,a5
  if (max == 0)
    80005804:	10078863          	beqz	a5,80005914 <virtio_disk_init+0x1d4>
  if (max < NUM)
    80005808:	471d                	li	a4,7
    8000580a:	10f77b63          	bgeu	a4,a5,80005920 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    8000580e:	afcfb0ef          	jal	80000b0a <kalloc>
    80005812:	0001e497          	auipc	s1,0x1e
    80005816:	d7648493          	addi	s1,s1,-650 # 80023588 <disk>
    8000581a:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    8000581c:	aeefb0ef          	jal	80000b0a <kalloc>
    80005820:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80005822:	ae8fb0ef          	jal	80000b0a <kalloc>
    80005826:	87aa                	mv	a5,a0
    80005828:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    8000582a:	6088                	ld	a0,0(s1)
    8000582c:	10050063          	beqz	a0,8000592c <virtio_disk_init+0x1ec>
    80005830:	0001e717          	auipc	a4,0x1e
    80005834:	d6073703          	ld	a4,-672(a4) # 80023590 <disk+0x8>
    80005838:	0e070a63          	beqz	a4,8000592c <virtio_disk_init+0x1ec>
    8000583c:	0e078863          	beqz	a5,8000592c <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    80005840:	6605                	lui	a2,0x1
    80005842:	4581                	li	a1,0
    80005844:	c50fb0ef          	jal	80000c94 <memset>
  memset(disk.avail, 0, PGSIZE);
    80005848:	0001e497          	auipc	s1,0x1e
    8000584c:	d4048493          	addi	s1,s1,-704 # 80023588 <disk>
    80005850:	6605                	lui	a2,0x1
    80005852:	4581                	li	a1,0
    80005854:	6488                	ld	a0,8(s1)
    80005856:	c3efb0ef          	jal	80000c94 <memset>
  memset(disk.used, 0, PGSIZE);
    8000585a:	6605                	lui	a2,0x1
    8000585c:	4581                	li	a1,0
    8000585e:	6888                	ld	a0,16(s1)
    80005860:	c34fb0ef          	jal	80000c94 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005864:	100017b7          	lui	a5,0x10001
    80005868:	4721                	li	a4,8
    8000586a:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    8000586c:	4098                	lw	a4,0(s1)
    8000586e:	100017b7          	lui	a5,0x10001
    80005872:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005876:	40d8                	lw	a4,4(s1)
    80005878:	100017b7          	lui	a5,0x10001
    8000587c:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005880:	649c                	ld	a5,8(s1)
    80005882:	0007869b          	sext.w	a3,a5
    80005886:	10001737          	lui	a4,0x10001
    8000588a:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    8000588e:	9781                	srai	a5,a5,0x20
    80005890:	10001737          	lui	a4,0x10001
    80005894:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005898:	689c                	ld	a5,16(s1)
    8000589a:	0007869b          	sext.w	a3,a5
    8000589e:	10001737          	lui	a4,0x10001
    800058a2:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800058a6:	9781                	srai	a5,a5,0x20
    800058a8:	10001737          	lui	a4,0x10001
    800058ac:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    800058b0:	10001737          	lui	a4,0x10001
    800058b4:	4785                	li	a5,1
    800058b6:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    800058b8:	00f48c23          	sb	a5,24(s1)
    800058bc:	00f48ca3          	sb	a5,25(s1)
    800058c0:	00f48d23          	sb	a5,26(s1)
    800058c4:	00f48da3          	sb	a5,27(s1)
    800058c8:	00f48e23          	sb	a5,28(s1)
    800058cc:	00f48ea3          	sb	a5,29(s1)
    800058d0:	00f48f23          	sb	a5,30(s1)
    800058d4:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800058d8:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800058dc:	100017b7          	lui	a5,0x10001
    800058e0:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    800058e4:	60e2                	ld	ra,24(sp)
    800058e6:	6442                	ld	s0,16(sp)
    800058e8:	64a2                	ld	s1,8(sp)
    800058ea:	6902                	ld	s2,0(sp)
    800058ec:	6105                	addi	sp,sp,32
    800058ee:	8082                	ret
    panic("could not find virtio disk");
    800058f0:	00002517          	auipc	a0,0x2
    800058f4:	e2850513          	addi	a0,a0,-472 # 80007718 <etext+0x718>
    800058f8:	ef9fa0ef          	jal	800007f0 <panic>
    panic("virtio disk FEATURES_OK unset");
    800058fc:	00002517          	auipc	a0,0x2
    80005900:	e3c50513          	addi	a0,a0,-452 # 80007738 <etext+0x738>
    80005904:	eedfa0ef          	jal	800007f0 <panic>
    panic("virtio disk should not be ready");
    80005908:	00002517          	auipc	a0,0x2
    8000590c:	e5050513          	addi	a0,a0,-432 # 80007758 <etext+0x758>
    80005910:	ee1fa0ef          	jal	800007f0 <panic>
    panic("virtio disk has no queue 0");
    80005914:	00002517          	auipc	a0,0x2
    80005918:	e6450513          	addi	a0,a0,-412 # 80007778 <etext+0x778>
    8000591c:	ed5fa0ef          	jal	800007f0 <panic>
    panic("virtio disk max queue too short");
    80005920:	00002517          	auipc	a0,0x2
    80005924:	e7850513          	addi	a0,a0,-392 # 80007798 <etext+0x798>
    80005928:	ec9fa0ef          	jal	800007f0 <panic>
    panic("virtio disk kalloc");
    8000592c:	00002517          	auipc	a0,0x2
    80005930:	e8c50513          	addi	a0,a0,-372 # 800077b8 <etext+0x7b8>
    80005934:	ebdfa0ef          	jal	800007f0 <panic>

0000000080005938 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005938:	7159                	addi	sp,sp,-112
    8000593a:	f486                	sd	ra,104(sp)
    8000593c:	f0a2                	sd	s0,96(sp)
    8000593e:	eca6                	sd	s1,88(sp)
    80005940:	e8ca                	sd	s2,80(sp)
    80005942:	e4ce                	sd	s3,72(sp)
    80005944:	e0d2                	sd	s4,64(sp)
    80005946:	fc56                	sd	s5,56(sp)
    80005948:	f85a                	sd	s6,48(sp)
    8000594a:	f45e                	sd	s7,40(sp)
    8000594c:	f062                	sd	s8,32(sp)
    8000594e:	ec66                	sd	s9,24(sp)
    80005950:	1880                	addi	s0,sp,112
    80005952:	8a2a                	mv	s4,a0
    80005954:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005956:	00c52c83          	lw	s9,12(a0)
    8000595a:	001c9c9b          	slliw	s9,s9,0x1
    8000595e:	1c82                	slli	s9,s9,0x20
    80005960:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80005964:	0001e517          	auipc	a0,0x1e
    80005968:	d4c50513          	addi	a0,a0,-692 # 800236b0 <disk+0x128>
    8000596c:	a64fb0ef          	jal	80000bd0 <acquire>
  for (int i = 0; i < 3; i++) {
    80005970:	4981                	li	s3,0
  for (int i = 0; i < NUM; i++) {
    80005972:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005974:	0001eb17          	auipc	s6,0x1e
    80005978:	c14b0b13          	addi	s6,s6,-1004 # 80023588 <disk>
  for (int i = 0; i < 3; i++) {
    8000597c:	4a8d                	li	s5,3
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    8000597e:	0001ec17          	auipc	s8,0x1e
    80005982:	c22c0c13          	addi	s8,s8,-990 # 800235a0 <disk+0x18>
    80005986:	a0bd                	j	800059f4 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80005988:	00fb0733          	add	a4,s6,a5
    8000598c:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80005990:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80005992:	0207c563          	bltz	a5,800059bc <virtio_disk_rw+0x84>
  for (int i = 0; i < 3; i++) {
    80005996:	2905                	addiw	s2,s2,1
    80005998:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    8000599a:	07590163          	beq	s2,s5,800059fc <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    8000599e:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    800059a0:	0001e717          	auipc	a4,0x1e
    800059a4:	be870713          	addi	a4,a4,-1048 # 80023588 <disk>
    800059a8:	87ce                	mv	a5,s3
    if (disk.free[i]) {
    800059aa:	01874683          	lbu	a3,24(a4)
    800059ae:	fee9                	bnez	a3,80005988 <virtio_disk_rw+0x50>
  for (int i = 0; i < NUM; i++) {
    800059b0:	2785                	addiw	a5,a5,1
    800059b2:	0705                	addi	a4,a4,1
    800059b4:	fe979be3          	bne	a5,s1,800059aa <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    800059b8:	57fd                	li	a5,-1
    800059ba:	c19c                	sw	a5,0(a1)
      for (int j = 0; j < i; j++)
    800059bc:	01205d63          	blez	s2,800059d6 <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    800059c0:	f9042503          	lw	a0,-112(s0)
    800059c4:	d07ff0ef          	jal	800056ca <free_desc>
      for (int j = 0; j < i; j++)
    800059c8:	4785                	li	a5,1
    800059ca:	0127d663          	bge	a5,s2,800059d6 <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    800059ce:	f9442503          	lw	a0,-108(s0)
    800059d2:	cf9ff0ef          	jal	800056ca <free_desc>
    sleep_prepare(&disk.free[0]);
    800059d6:	8562                	mv	a0,s8
    800059d8:	d1afc0ef          	jal	80001ef2 <sleep_prepare>
    release(&disk.vdisk_lock);
    800059dc:	0001e917          	auipc	s2,0x1e
    800059e0:	cd490913          	addi	s2,s2,-812 # 800236b0 <disk+0x128>
    800059e4:	854a                	mv	a0,s2
    800059e6:	a76fb0ef          	jal	80000c5c <release>
    sleep();
    800059ea:	d44fc0ef          	jal	80001f2e <sleep>
    acquire(&disk.vdisk_lock);
    800059ee:	854a                	mv	a0,s2
    800059f0:	9e0fb0ef          	jal	80000bd0 <acquire>
  for (int i = 0; i < 3; i++) {
    800059f4:	f9040613          	addi	a2,s0,-112
    800059f8:	894e                	mv	s2,s3
    800059fa:	b755                	j	8000599e <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800059fc:	f9042503          	lw	a0,-112(s0)
    80005a00:	00451693          	slli	a3,a0,0x4

  if (write)
    80005a04:	0001e797          	auipc	a5,0x1e
    80005a08:	b8478793          	addi	a5,a5,-1148 # 80023588 <disk>
    80005a0c:	00a50713          	addi	a4,a0,10
    80005a10:	0712                	slli	a4,a4,0x4
    80005a12:	973e                	add	a4,a4,a5
    80005a14:	01703633          	snez	a2,s7
    80005a18:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005a1a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005a1e:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80005a22:	6398                	ld	a4,0(a5)
    80005a24:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a26:	0a868613          	addi	a2,a3,168
    80005a2a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80005a2c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005a2e:	6390                	ld	a2,0(a5)
    80005a30:	00d605b3          	add	a1,a2,a3
    80005a34:	4741                	li	a4,16
    80005a36:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005a38:	4805                	li	a6,1
    80005a3a:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80005a3e:	f9442703          	lw	a4,-108(s0)
    80005a42:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80005a46:	0712                	slli	a4,a4,0x4
    80005a48:	963a                	add	a2,a2,a4
    80005a4a:	058a0593          	addi	a1,s4,88
    80005a4e:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005a50:	0007b883          	ld	a7,0(a5)
    80005a54:	9746                	add	a4,a4,a7
    80005a56:	40000613          	li	a2,1024
    80005a5a:	c710                	sw	a2,8(a4)
  if (write)
    80005a5c:	001bb613          	seqz	a2,s7
    80005a60:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005a64:	00166613          	ori	a2,a2,1
    80005a68:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005a6c:	f9842583          	lw	a1,-104(s0)
    80005a70:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005a74:	00250613          	addi	a2,a0,2
    80005a78:	0612                	slli	a2,a2,0x4
    80005a7a:	963e                	add	a2,a2,a5
    80005a7c:	577d                	li	a4,-1
    80005a7e:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80005a82:	0592                	slli	a1,a1,0x4
    80005a84:	98ae                	add	a7,a7,a1
    80005a86:	03068713          	addi	a4,a3,48
    80005a8a:	973e                	add	a4,a4,a5
    80005a8c:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005a90:	6398                	ld	a4,0(a5)
    80005a92:	972e                	add	a4,a4,a1
    80005a94:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005a98:	4689                	li	a3,2
    80005a9a:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005a9e:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005aa2:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80005aa6:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005aaa:	6794                	ld	a3,8(a5)
    80005aac:	0026d703          	lhu	a4,2(a3)
    80005ab0:	8b1d                	andi	a4,a4,7
    80005ab2:	0706                	slli	a4,a4,0x1
    80005ab4:	96ba                	add	a3,a3,a4
    80005ab6:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80005aba:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005abe:	6798                	ld	a4,8(a5)
    80005ac0:	00275783          	lhu	a5,2(a4)
    80005ac4:	2785                	addiw	a5,a5,1
    80005ac6:	00f71123          	sh	a5,2(a4)
    80005aca:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005ace:	100017b7          	lui	a5,0x10001
    80005ad2:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80005ad6:	004a2783          	lw	a5,4(s4)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80005ada:	0001e497          	auipc	s1,0x1e
    80005ade:	bd648493          	addi	s1,s1,-1066 # 800236b0 <disk+0x128>
  while (b->disk == 1) {
    80005ae2:	4905                	li	s2,1
    80005ae4:	03079163          	bne	a5,a6,80005b06 <virtio_disk_rw+0x1ce>
    sleep_prepare(b);
    80005ae8:	8552                	mv	a0,s4
    80005aea:	c08fc0ef          	jal	80001ef2 <sleep_prepare>
    release(&disk.vdisk_lock);
    80005aee:	8526                	mv	a0,s1
    80005af0:	96cfb0ef          	jal	80000c5c <release>
    sleep();
    80005af4:	c3afc0ef          	jal	80001f2e <sleep>
    acquire(&disk.vdisk_lock);
    80005af8:	8526                	mv	a0,s1
    80005afa:	8d6fb0ef          	jal	80000bd0 <acquire>
  while (b->disk == 1) {
    80005afe:	004a2783          	lw	a5,4(s4)
    80005b02:	ff2783e3          	beq	a5,s2,80005ae8 <virtio_disk_rw+0x1b0>
  }

  disk.info[idx[0]].b = 0;
    80005b06:	f9042903          	lw	s2,-112(s0)
    80005b0a:	00290713          	addi	a4,s2,2
    80005b0e:	0712                	slli	a4,a4,0x4
    80005b10:	0001e797          	auipc	a5,0x1e
    80005b14:	a7878793          	addi	a5,a5,-1416 # 80023588 <disk>
    80005b18:	97ba                	add	a5,a5,a4
    80005b1a:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005b1e:	0001e997          	auipc	s3,0x1e
    80005b22:	a6a98993          	addi	s3,s3,-1430 # 80023588 <disk>
    80005b26:	00491713          	slli	a4,s2,0x4
    80005b2a:	0009b783          	ld	a5,0(s3)
    80005b2e:	97ba                	add	a5,a5,a4
    80005b30:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005b34:	854a                	mv	a0,s2
    80005b36:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005b3a:	b91ff0ef          	jal	800056ca <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80005b3e:	8885                	andi	s1,s1,1
    80005b40:	f0fd                	bnez	s1,80005b26 <virtio_disk_rw+0x1ee>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005b42:	0001e517          	auipc	a0,0x1e
    80005b46:	b6e50513          	addi	a0,a0,-1170 # 800236b0 <disk+0x128>
    80005b4a:	912fb0ef          	jal	80000c5c <release>
}
    80005b4e:	70a6                	ld	ra,104(sp)
    80005b50:	7406                	ld	s0,96(sp)
    80005b52:	64e6                	ld	s1,88(sp)
    80005b54:	6946                	ld	s2,80(sp)
    80005b56:	69a6                	ld	s3,72(sp)
    80005b58:	6a06                	ld	s4,64(sp)
    80005b5a:	7ae2                	ld	s5,56(sp)
    80005b5c:	7b42                	ld	s6,48(sp)
    80005b5e:	7ba2                	ld	s7,40(sp)
    80005b60:	7c02                	ld	s8,32(sp)
    80005b62:	6ce2                	ld	s9,24(sp)
    80005b64:	6165                	addi	sp,sp,112
    80005b66:	8082                	ret

0000000080005b68 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005b68:	1101                	addi	sp,sp,-32
    80005b6a:	ec06                	sd	ra,24(sp)
    80005b6c:	e822                	sd	s0,16(sp)
    80005b6e:	e426                	sd	s1,8(sp)
    80005b70:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005b72:	0001e497          	auipc	s1,0x1e
    80005b76:	a1648493          	addi	s1,s1,-1514 # 80023588 <disk>
    80005b7a:	0001e517          	auipc	a0,0x1e
    80005b7e:	b3650513          	addi	a0,a0,-1226 # 800236b0 <disk+0x128>
    80005b82:	84efb0ef          	jal	80000bd0 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005b86:	100017b7          	lui	a5,0x10001
    80005b8a:	53b8                	lw	a4,96(a5)
    80005b8c:	8b0d                	andi	a4,a4,3
    80005b8e:	100017b7          	lui	a5,0x10001
    80005b92:	d3f8                	sw	a4,100(a5)
    80005b94:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80005b98:	689c                	ld	a5,16(s1)
    80005b9a:	0204d703          	lhu	a4,32(s1)
    80005b9e:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005ba2:	04f70663          	beq	a4,a5,80005bee <virtio_disk_intr+0x86>
    80005ba6:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005baa:	6898                	ld	a4,16(s1)
    80005bac:	0204d783          	lhu	a5,32(s1)
    80005bb0:	8b9d                	andi	a5,a5,7
    80005bb2:	078e                	slli	a5,a5,0x3
    80005bb4:	97ba                	add	a5,a5,a4
    80005bb6:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    80005bb8:	00278713          	addi	a4,a5,2
    80005bbc:	0712                	slli	a4,a4,0x4
    80005bbe:	9726                	add	a4,a4,s1
    80005bc0:	01074703          	lbu	a4,16(a4)
    80005bc4:	e321                	bnez	a4,80005c04 <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005bc6:	0789                	addi	a5,a5,2
    80005bc8:	0792                	slli	a5,a5,0x4
    80005bca:	97a6                	add	a5,a5,s1
    80005bcc:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80005bce:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005bd2:	b8cfc0ef          	jal	80001f5e <wakeup>

    disk.used_idx += 1;
    80005bd6:	0204d783          	lhu	a5,32(s1)
    80005bda:	2785                	addiw	a5,a5,1
    80005bdc:	17c2                	slli	a5,a5,0x30
    80005bde:	93c1                	srli	a5,a5,0x30
    80005be0:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80005be4:	6898                	ld	a4,16(s1)
    80005be6:	00275703          	lhu	a4,2(a4)
    80005bea:	faf71ee3          	bne	a4,a5,80005ba6 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005bee:	0001e517          	auipc	a0,0x1e
    80005bf2:	ac250513          	addi	a0,a0,-1342 # 800236b0 <disk+0x128>
    80005bf6:	866fb0ef          	jal	80000c5c <release>
}
    80005bfa:	60e2                	ld	ra,24(sp)
    80005bfc:	6442                	ld	s0,16(sp)
    80005bfe:	64a2                	ld	s1,8(sp)
    80005c00:	6105                	addi	sp,sp,32
    80005c02:	8082                	ret
      panic("virtio_disk_intr status");
    80005c04:	00002517          	auipc	a0,0x2
    80005c08:	bcc50513          	addi	a0,a0,-1076 # 800077d0 <etext+0x7d0>
    80005c0c:	be5fa0ef          	jal	800007f0 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	0000100f          	fence.i
    800060a0:	12000073          	sfence.vma
    800060a4:	18051073          	csrw	satp,a0
    800060a8:	12000073          	sfence.vma
    800060ac:	02000537          	lui	a0,0x2000
    800060b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060b2:	0536                	slli	a0,a0,0xd
    800060b4:	02853083          	ld	ra,40(a0)
    800060b8:	03053103          	ld	sp,48(a0)
    800060bc:	03853183          	ld	gp,56(a0)
    800060c0:	04053203          	ld	tp,64(a0)
    800060c4:	04853283          	ld	t0,72(a0)
    800060c8:	05053303          	ld	t1,80(a0)
    800060cc:	05853383          	ld	t2,88(a0)
    800060d0:	7120                	ld	s0,96(a0)
    800060d2:	7524                	ld	s1,104(a0)
    800060d4:	7d2c                	ld	a1,120(a0)
    800060d6:	6150                	ld	a2,128(a0)
    800060d8:	6554                	ld	a3,136(a0)
    800060da:	6958                	ld	a4,144(a0)
    800060dc:	6d5c                	ld	a5,152(a0)
    800060de:	0a053803          	ld	a6,160(a0)
    800060e2:	0a853883          	ld	a7,168(a0)
    800060e6:	0b053903          	ld	s2,176(a0)
    800060ea:	0b853983          	ld	s3,184(a0)
    800060ee:	0c053a03          	ld	s4,192(a0)
    800060f2:	0c853a83          	ld	s5,200(a0)
    800060f6:	0d053b03          	ld	s6,208(a0)
    800060fa:	0d853b83          	ld	s7,216(a0)
    800060fe:	0e053c03          	ld	s8,224(a0)
    80006102:	0e853c83          	ld	s9,232(a0)
    80006106:	0f053d03          	ld	s10,240(a0)
    8000610a:	0f853d83          	ld	s11,248(a0)
    8000610e:	10053e03          	ld	t3,256(a0)
    80006112:	10853e83          	ld	t4,264(a0)
    80006116:	11053f03          	ld	t5,272(a0)
    8000611a:	11853f83          	ld	t6,280(a0)
    8000611e:	7928                	ld	a0,112(a0)
    80006120:	10200073          	sret
	...
