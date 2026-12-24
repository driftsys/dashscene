// Random instances of every kind through both texts, compared bit for bit.
int main(int c,char**v){
 std::mt19937 g(7);
 auto U=[&](float a,float b){return a+(b-a)*(float)(g()/4294967296.0);};
 auto I=[&](int n){return (int)(g()%n);};
 auto W=[&](float f){return bits<unsigned>(f);};
 int kinds=atoi(v[1]); long T=atol(v[2]);
 long bad[4]={},n[4]={},ink[4]={},badpos=0;
 for(long t=0;t<T;t++){
  auto fill=[&](Buf&b,int k,float lo,float hi){b.n=k;for(int i=0;i<k;i++)for(int j=0;j<4;j++)b.r[i].value[j]=W(U(lo,hi));};
  int k=I(kinds); if(kinds==4&&I(2))k=3; int row=I(3);
  fill(_DsPaints_buf,8+3*12,0,1);
  for(int r=0;r<3;r++) _DsPaints_buf.r[8+12*r+1].value[2]=W((float)I(4));
  fill(_DsStrokes_buf,6,0,1);
  for(int r=0;r<3;r++){_DsStrokes_buf.r[2*r+1].value[0]=W(U(0.5f,12));_DsStrokes_buf.r[2*r+1].value[1]=W((float)I(3));}
  fill(_DsGlyphs_buf,6,0,1);
  for(int r=0;r<3;r++){unsigned*w=_DsGlyphs_buf.r[2*r+1].value;w[0]=W(1.0f/512);w[1]=W(1.0f/256);w[2]=W(U(1,8));w[3]=W(I(8)?1.0f:0.0f);}
  fill(_DsClipBoxes_buf,8,0,60);
  for(int r=0;r<4;r++)for(int j=2;j<4;j++)_DsClipBoxes_buf.r[2*r].value[j]=W(U(20,200));
  fill(_DsExtents_buf,4,0,200);
  vec4 Gl; Gl.x=I(10)?U(0.3f,2):0.0f; Gl.y=I(3); Gl.z=8; Gl.w=3; _DsGlobals=Gl; _DsCutoff=0.0f;
  vec4 q,co,sh,pv;
  q.x=U(0,50);q.y=U(0,50);q.z=U(10,150);q.w=U(10,150);
  int sharp=I(2);
  for(int j=0;j<4;j++)co[j]=(sharp||I(2))?0.0f:U(0,40);
  sh.x=I(2)?1.0f:U(0,1);sh.y=U(0,6);sh.z=I(2)?0.0f:U(-3,3);sh.w=I(2)?0.0f:(float)((1+I(4))*16+I(16));
  pv.x=U(0,100);pv.y=U(0,100);pv.z=0;pv.w=0;
  unsigned p[4]={(unsigned)k,(unsigned)row,(unsigned)I(2),(unsigned)I(3)};
  int id=I(4); _DsFirstInstance=I(4); gl_InstanceID=id; gl_VertexID=I(6);
  unsigned*w=_DsInstances_buf[id+_DsFirstInstance].value;
  for(int j=0;j<4;j++){w[j]=W(q[j]);w[4+j]=W(co[j]);w[8+j]=W(sh[j]);w[12+j]=W(pv[j]);w[16+j]=p[j];}
  vec4*R=unity_DOTSInstanceDataRaw;
  R[16+id]=q;R[32+id]=co;R[48+id]=sh;R[64+id]=pv;
  vec4 pf; for(int j=0;j<4;j++)pf[j]=bits<float>(p[j]); R[80+id]=pf;
  const unsigned per=0x80000000u;
  unity_DOTSInstancingF16_Metadata_DsQuad=per|256;unity_DOTSInstancingF16_Metadata_DsCorners=per|512;
  unity_DOTSInstancingF16_Metadata_DsShade=per|768;unity_DOTSInstancingF16_Metadata_DsPivot=per|1024;
  unity_DOTSInstancingU16_Metadata_DsPaint=per|1280;
  unity_DOTSInstancingF48_Metadataunity_ObjectToWorld=1536;unity_DOTSInstancingF128_Metadataunity_SHCoefficients=1600;
  for(int i=96;i<112;i++)for(int j=0;j<4;j++)R[i][j]=U(-1,1);
  for(int i=0;i<8;i++){uvec4 x=0;x.x=i;unity_DOTSVisibleInstances[i].VisibleData=x;}
  auto rv=[&](){vec4 x;for(int j=0;j<4;j++)x[j]=U(-1,1);return x;};
  for(int i=0;i<4;i++){hlslcc_mtx4x4unity_MatrixVP[i]=rv();hlslcc_mtx4x4unity_ObjectToWorld[i]=rv();}
  _MainLightColor=rv();_MainLightPosition=rv();unity_DOTS_SHAr=rv();unity_DOTS_SHAg=rv();unity_DOTS_SHAb=rv();
  unity_DOTS_SHBr=rv();unity_DOTS_SHBg=rv();unity_DOTS_SHBb=rv();unity_DOTS_SHC=rv();
  h_pos.x=I(2);h_pos.y=I(2);h_pos.z=0;h_pos.w=1;h_other=rv();
  h_vs_TEXCOORD0.x=q.x+U(-0.1f,1.1f)*q.z;h_vs_TEXCOORD0.y=q.y+U(-0.1f,1.1f)*q.w;
  if(I(2)){int e=I(4);float o=U(-3,3);if(e<2)h_vs_TEXCOORD0.x=q.x+(e?q.z:0)+o;else h_vs_TEXCOORD0.y=q.y+(e==3?q.w:0)+o;}
  h_vs_TEXCOORD1=h_vs_TEXCOORD0; if(I(3)==0){h_vs_TEXCOORD1.x=U(0,200);h_vs_TEXCOORD1.y=U(0,200);}
  vec4 rb,ra,pb,pa; run_all(rb,ra,pb,pa); n[k]++;
  bool d=false,dp=false;
  for(int j=0;j<4;j++){
   float x=rb[j],y=ra[j]; if(W(x)!=W(y)&&!(x!=x&&y!=y))d=true;
   float s=pb[j],u=pa[j]; if(W(s)!=W(u))dp=true;
  }
  if(dp)badpos++;
  if(d&&bad[k]++<1)printf("  kind %d row %d: %.9g %.9g %.9g %.9g | %.9g %.9g %.9g %.9g\n",k,row,rb.x,rb.y,rb.z,rb.w,ra.x,ra.y,ra.z,ra.w);
  if(ra.w>0)ink[k]++;
 }
 for(int k=0;k<kinds;k++)printf("  kind %d: %ld samples, %ld with alpha > 0, %ld differ\n",k,n[k],ink[k],bad[k]);
 printf("  positions that differ: %ld\n",badpos);
}
