<%@ page contentType="text/html; charset=UTF-8"%>
<%@ page import="java.time.LocalDateTime" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.io.BufferedWriter" %>
<%@ page import="java.io.FileWriter" %>
<%@ page import="java.io.IOException" %>
<%@ page import="ex.Link" %>
<%@ page import="ex.BoardSession" %>
<%@ page import="ex.LinkResult" %>
<%@ page import="java.util.regex.*" %>

<%!
//* パラメータ
final int rolesNum = 10;
final int minPlayerNum = 4;
final int maxPlayerNum = 21;
final String[] rolesStr = {"村人","占い師","霊能者","狩人","埋毒者","共有者","妖狐","背徳者","人狼","狂信者"};
final String[] rolesEn = {"villager","seer","medium","bodyguard","toxic","freemason","foxspirit","immoralist","werewolf","fanatic"};
final String[] roleBackColor = {"#d4c3ff","#f5bbff","#ffbbcc","#c4ffb3","#ffdd99","#b3ffc7","#ffff91","#c1daff","#ff9999","#d9ff93"}; //#ffcc90
final String[] sideBackColor = {"#ffffff","#f5bbff","#ffbbcc","#c4ffb3","#ffdd99","#b3ffc7","#44445d","#44445d","#5d4444","#5d4444"};
final String[] roleLightColor = {"#f3edff","#faddff","#ffe4f2","#eaffdc","#fff7c9","#dfffe7","#ffffcc","#eff3ff","#ffddd5","#f0ffc3"}; //#ffecc7
final String[] roleSemiLightColor = {"#e7d4ff","#f8c9ff","#ffd5f1","#d5ffc9","#ffefa7","#c5ffdd","#ffffa7","#cedfff","#ffc1bc","#ddffae"}; //#ffe3a0
final String[] roleColor = {"#6655ff","#c34cff","#ff5eb1","#1ee800","#ffaa0f","#00e883","#ffd700","#4991ff","#ff2922","#89dc00"}; //#ff8011

final String[] sideStr = {"<span class='green'>村人陣営</span>","<span class='green'>村人陣営</span>","<span class='green'>村人陣営</span>","<span class='green'>村人陣営</span>","<span class='green'>村人陣営</span>",
							"<span class='green'>村人陣営</span>","<span class='blue'>妖狐陣営</span>","<span class='blue'>妖狐陣営</span>","<span class='red'>人狼陣営</span>","<span class='red'>人狼陣営</span>"};
final String[] speciesStr = {"<span class='green'>人間</span>","<span class='green'>人間</span>","<span class='green'>人間</span>","<span class='green'>人間</span>","<span class='green'>人間</span>",
							"<span class='green'>人間</span>","<span class='blue'>妖狐</span>","<span class='green'>人間</span>","<span class='red'>人狼</span>","<span class='green'>人間</span>"};
final String[] roleExplainStr = {
		"特に能力はない.",
		"夜に1人を占い, その対象が人狼かどうか分かる.　また妖狐を占った場合妖狐は死亡する. (呪殺)",
		"昨日追放した対象が人狼かどうか分かる.",
		"夜に自身を除く1人を護衛することができる.",
		"追放された場合生存者から1人(ランダム)を毒殺し, 襲撃された場合人狼のうち1人(襲撃狼orランダム)を毒殺する.",
		"お互い他の共有者が誰か知っている.  (※騙り未対応) ",
		"人狼に襲撃されても死亡しない.　占い師に占われると死亡する.",
		"妖狐が誰か知っている.　妖狐が死亡すると後を追って死亡する.",
		"夜に他の人狼と相談して1人を襲撃できる.　護衛先や妖狐は襲撃しても死亡しない.",
		"人狼の味方をする人間であり, 人狼が誰か知っている.　(狂人と狂信者は同じ扱い.　狂人は人狼が誰か知らない. )"
		};
final String[] anotherName = {"市民, 人間","予言者","霊媒師","騎士, 護衛","猫又","共鳴者, 双子","ハムスター人間, 妖魔","","","裏切り者, 多重人格"};

HttpServletRequest request;

boolean isStart = true;

/** ボタンの種類判定 */
String commandName = "";

boolean err = false;

//* 現在の日数
Integer nowDay = 1;
int maxDay = 1;

//* 配役人数
int[] roleNum = {1,1,1,1,1,2,1,2,3,1};
int castNum = 0;

/** pl名 */
String[] players = {"1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20","21"};

/** 役職フィルタ */
String[] filter = {" "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "};

int[][] notfilter = {
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
					{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
					};
boolean[] notfilterprint = {false,false,false,false,false,false,false,false,false,false};

/** 欠けid */
int lackId = -1;

/** 状態 */
String[] states = {"生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存"};
String[] statesBefore = {"生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存"};

/** 状態日数 */
Integer[] statedays = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1};

/** 役職CO */
String[] COs = {" "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "};

/** CO日数 */
Integer[] COdays = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1};

/** 対象 */
Integer[][] targets;

/** 結果 */
String[][] results;

boolean isNight = false;
String changeState = "";

//* 各種設定
boolean firstDivine = true;
boolean selfAttack = false;
boolean noAttack = false;
boolean lack = true;
boolean isContinue = false;
boolean notOver = false;
String[] outHide;

int selfId = -1;
String selfRole = " ";

String partnersHtml = "";

List<Integer> partners = new ArrayList<>();


String arrangeTotalHtml = "";

String fileContent = "-";

static final Object LOCK = new Object();
LinkResult lastResult;

String[][] solveData(String input, boolean notOver) {
	lastResult = Link.solve(input, notOver);
	return lastResult.data;
}

void loadState(BoardSession s) {
	autoDay = false;
	isStart = s.isStart; err = s.err; nowDay = s.nowDay; maxDay = s.maxDay;
	roleNum = s.roleNum; castNum = s.castNum; players = s.players; filter = s.filter;
	notfilter = s.notfilter; notfilterprint = s.notfilterprint; lackId = s.lackId;
	states = s.states; statesBefore = s.statesBefore; statedays = s.statedays;
	COs = s.COs; COdays = s.COdays; targets = s.targets; results = s.results;
	isNight = s.isNight; changeState = s.changeState; firstDivine = s.firstDivine;
	selfAttack = s.selfAttack; noAttack = s.noAttack; lack = s.lack;
	isContinue = s.isContinue; notOver = s.notOver; outHide = s.outHide;
	selfId = s.selfId; selfRole = s.selfRole; partnersHtml = s.partnersHtml;
	partners = s.partners; arrangeTotalHtml = s.arrangeTotalHtml; fileContent = s.fileContent;
}

void saveState(BoardSession s) {
	s.isStart = isStart; s.err = err; s.nowDay = nowDay; s.maxDay = maxDay;
	s.roleNum = roleNum; s.castNum = castNum; s.players = players; s.filter = filter;
	s.notfilter = notfilter; s.notfilterprint = notfilterprint; s.lackId = lackId;
	s.states = states; s.statesBefore = statesBefore; s.statedays = statedays;
	s.COs = COs; s.COdays = COdays; s.targets = targets; s.results = results;
	s.isNight = isNight; s.changeState = changeState; s.firstDivine = firstDivine;
	s.selfAttack = selfAttack; s.noAttack = noAttack; s.lack = lack;
	s.isContinue = isContinue; s.notOver = notOver; s.outHide = outHide;
	s.selfId = selfId; s.selfRole = selfRole; s.partnersHtml = partnersHtml;
	s.partners = partners; s.arrangeTotalHtml = arrangeTotalHtml; s.fileContent = fileContent;
}

boolean hideStats = false;
int[] statsOverride = null;

String viewsHtml(List<LinkResult.View> views) {
	StringBuilder rows = new StringBuilder();
	StringBuilder body = new StringBuilder();
	String[] roles = {"占い師", "霊能者", "狩人", "埋毒者"};
	int uid = 0;
	hideStats = true;
	for(String role : roles) {
		String roleHtml = "<span style='color: " + roleColor[roleStrToId(role)] + "; font-weight: 588;'>" + role + "</span>";
		StringBuilder sel = new StringBuilder();
		boolean any = false;
		int idx = 0;
		for(LinkResult.View v : views) {
			if(!v.role.equals(role)) { continue; }
			String who = v.name + (v.hidden ? "(潜伏死亡)" : "");
			String key = role + "|" + (idx++);
			if(v.bankrupt) {
				if(v.hidden) { continue; }
				any = true;
				//*(可能性なし)
				sel.append("<button type='button' class='tab-btn view-btn off' disabled style='--rl:" + roleLightColor[roleStrToId(role)] + ";'>" + who + "</button>");
				continue;
			}
			any = true;
			String id = "vw_" + (uid++);
			int rid = roleStrToId(role);
			String colorAttr = " style='--rc:" + roleColor[rid] + "; --rl:" + roleLightColor[rid] + "; --rb:" + roleBackColor[rid] + ";'";
			sel.append("<button type='button' class='tab-btn view-btn" + (v.hidden ? " hid" : " colored") + "' data-target='" + id
				+ "' data-key='" + key + "'" + colorAttr + ">" + who + "</button>");
			statsOverride = new int[]{v.maxAliveNon, v.maxAliveWolf, v.maxAliveFox, v.disition};
			body.append("<div class='view-item' id='" + id + "' style='display:none;'>"
				+ getArrangeHtml(who + " <span style='font-size:13px;'>視点</span>", refactData(v.data)) + "</div>");
			statsOverride = null;
		}
		if(any) {
			rows.append("<div class='view-select'><span class='view-head'>" + roleHtml + " 視点</span>" + sel + "</div>");
		}
	}
	hideStats = false;
	return "<div class='view-rows' style='display:none;'>" + rows + "</div><div id='view-bodies'>" + body + "</div>";
}

boolean autoDay = false;

boolean isInfoDay(int i, int d) {
	if(COs[i].equals("占い師") || COs[i].equals("狩人")) { return d == maxDay; }
	if(COs[i].equals("霊能者")) { return d >= 1 && d == maxDay - 1; }
	return false;
}

%>


<%
request.setCharacterEncoding("UTF-8");
synchronized (LOCK) {
BoardSession st = (BoardSession) session.getAttribute("board");
if (st == null) { st = new BoardSession(); }
loadState(st);
this.request = request;
//System.out.println(request.getParameter("nc_1_1"));
/** ボタンの種類判定 */
commandName = request.getParameter("button");

//System.out.println(commandName);

//boolean readIsNight = isNight;
if(command("読み込み")) {
	//nowDay = 1;
	request.setCharacterEncoding("UTF-8");
  	fileContent = request.getParameter("fileContent");
  	if(fileContent != null) {
  		readInput(true);
  	}
}

if(lack && castNum > 0) {
	states[castNum - 1] = "生存";
}


boolean isCastError = false;

if(!isCompInitTargets()) {
	initInfoTarget();
}
if(!isCompInitResults()) {
	initInfoResult();
}

if(command("配役検索")) {
	String sear = request.getParameter("searchcast");
	if(sear != null) {
		sear = sear.trim().toLowerCase();
		String zenkaku = "０１２３４５６７８９";
        String hankaku = "0123456789";

        StringBuilder sb = new StringBuilder();
        for (char c : sear.toCharArray()) {
            int index = zenkaku.indexOf(c);
            if (index >= 0) {
                sb.append(hankaku.charAt(index));
            } else {
                sb.append(c);
            }
        }
        sear = sb.toString();
        //System.out.println(sear);
        setCast(sear);
	}
}

if(command("リセット")) {
	reset();
}
//

if(!command("配役検索") && !command("読み込み")) {
	//* 配役
	updateCast();
	//* プレイヤー名
	updatePlayer();
	//* 役職指定
	updateFilter();
	//* 状態
	updateStates();
	//* 役職CO
	updateComingOut();
	//* 設定
	updateProperty();
	//* 昼夜
	updateTime();
	//* 結果情報
	updateInfomation();
}
if(isStart) {
	lack = true;
	isStart = false;
}

castNum = 0;

// ** int[] roleNum = {3,1,1,1,0,1,3,0,1,1};
for(Integer n : roleNum) {
	castNum += n;
}

if(!command("配役検索") && !command("読み込み")) {
	updateSelf();
	updatePartner();
}

if(command("読み込み")) {
	//readInput();
	
}

if(command("リセット")) {
	reset();
}
if(command("plリセット")) {
	plreset();
}

//System.out.println(commandName);
if(command("整理実行")) {
	executeArrangement();
}


for(String s : states) {
	//System.out.print(s + " ");
}

nowDay = maxDay;

%>

<%-- command --%>
<%!
boolean command(String name) {
	if(commandName != null) {
		if(commandName.equals(name)) {
			return true;
		}
	}
	return false;
}
%>

<%-- 配役検索 --%>
<%!
void setCast(String sear) {
	if(sear.equals("init")) {
		int[] tmp = {1,1,1,1,1,2,1,2,3,1};
		roleNum = tmp;
		selfAttack = false;
		noAttack = false;
		lack = true;
		reset();
		return;
	}
	if(sear.equals("アシキ") || sear.equals("ア式") || sear.equals("あしき")) {
		int[] tmp = {6,1,1,1,0,0,0,0,3,1};
		roleNum = tmp;
		selfAttack = false;
		noAttack = false;
		lack = false;
		reset();
		return;
	}
	if(sear.equals("最大式")) {
		int[] tmp = {5,1,1,1,0,0,0,0,2,1};
		roleNum = tmp;
		selfAttack = false;
		noAttack = false;
		lack = false;
		reset();
		return;
	}
	if(sear.equals("9人気") || sear.equals("9人人気村")) {
		int[] tmp = {3,1,1,1,0,0,0,0,2,1};
		roleNum = tmp;
		selfAttack = true;
		noAttack = true;
		lack = false;
		reset();
		return;
	}
	
	String nump = sear.replaceAll("[^0-9]", "");
	if(!nump.equals("")) {
		int n = Integer.parseInt(nump);
		String pt = sear.replaceAll("[0-9]", "");
		pt = pt.replaceAll("ｂ", "b").replaceAll("ｄ", "d").replaceAll("ｃ", "c");
		if(pt.equals("a") || pt.equals("b") || pt.equals("c") || pt.equals("d")) {
			ptcast(n, pt);
		}
		if(pt.equals("a猫") || pt.equals("b猫") || pt.equals("d猫") || pt.equals("a埋毒") || pt.equals("b埋毒") || pt.equals("d埋毒") || pt.equals("a埋") || pt.equals("b埋") || pt.equals("d埋")
			|| pt.equals("aねこ") || pt.equals("bねこ") || pt.equals("dねこ")
			|| pt.equals("aneko") || pt.equals("bneko") || pt.equals("dneko")) {
			pt = pt.substring(0,1);
			ptcast(n, pt);
			roleNum[roleStrToId("村人")] -= 2; roleNum[roleStrToId("人狼")] += 1; roleNum[roleStrToId("埋毒者")] += 1; 
		}
	}
}

void ptcast(int n, String pt) {
	int[][] A = { {}, {}, {}, {},
				{2,1,0,0,0,0,0,0,1,0}, //* 4
				{3,1,0,0,0,0,0,0,1,0}, //* 5
				{4,1,0,0,0,0,0,0,1,0}, //* 6
				{5,1,0,0,0,0,0,0,1,0}, //* 7
				{5,1,0,0,0,0,0,0,2,0}, //* 8
				{5,1,1,0,0,0,0,0,2,0}, //* 9
				{5,1,1,0,0,0,0,0,2,1}, //* 10
				{5,1,1,1,0,0,0,0,2,1}, //* 11
				{6,1,1,1,0,0,0,0,2,1}, //* 12
				{5,1,1,1,0,2,0,0,2,1}, //* 13
				{5,1,1,1,0,2,1,0,2,1}, //* 14
				{6,1,1,1,0,2,1,0,2,1}, //* 15
				{6,1,1,1,0,2,1,0,3,1}, //* 16
				{7,1,1,1,0,2,1,0,3,1}, //* 17
				{8,1,1,1,0,2,1,0,3,1}, //* 18
				{9,1,1,1,0,2,1,0,3,1}, //* 19
				{9,1,1,1,0,2,1,0,4,1}, //* 20
				};
	int[][] B = { {}, {}, {}, {},
			{2,1,0,0,0,0,0,0,1,0}, //* 4
			{2,1,0,0,0,0,1,0,1,0}, //* 5
			{3,1,0,0,0,0,1,0,1,0}, //* 6
			{4,1,0,0,0,0,1,0,1,0}, //* 7
			{4,1,0,0,0,0,1,0,1,1}, //* 8
			{3,1,1,1,0,0,1,0,2,0}, //* 9
			{4,1,1,1,0,0,1,0,2,0}, //* 10
			{4,1,1,1,0,0,1,0,2,1}, //* 11
			{5,1,1,1,0,0,1,0,2,1}, //* 12
			{4,1,1,1,0,2,1,0,2,1}, //* 13
			{5,1,1,1,0,2,1,0,2,1}, //* 14
			{6,1,1,1,0,2,1,0,2,1}, //* 15
			};
	int[][] C = { {}, {}, {}, {},
			{1,1,1,0,0,0,0,0,1,0}, //* 4
			{1,1,0,1,0,0,0,0,1,1}, //* 5
			{0,1,0,1,0,0,0,0,1,3}, //* 6
			{2,1,1,1,0,0,0,0,1,1}, //* 7
			{1,1,1,0,0,2,0,0,2,1}, //* 8
			{3,1,1,1,0,0,1,0,1,1}, //* 9
			{}, //* 10
			{}, //* 11
			{3,1,1,1,0,2,1,0,2,1}, //* 12
			};
	int[][] D = { {}, {}, {}, {},
			{2,1,0,0,0,0,0,0,1,0}, //* 4
			{3,1,0,0,0,0,0,0,1,0}, //* 5
			{0,1,0,1,0,0,0,0,1,3}, //* 6
			{5,1,0,0,0,0,0,0,1,0}, //* 7
			{5,1,0,0,0,0,0,0,2,0}, //* 8
			{4,1,0,0,0,0,1,2,1,0}, //* 9
			{5,1,1,0,0,0,0,0,2,1}, //* 10
			{5,1,1,1,0,0,0,0,2,1}, //* 11
			{6,1,1,1,0,0,0,0,2,1}, //* 12
			{5,1,1,1,0,2,0,0,2,1}, //* 13
			{4,1,1,1,0,2,1,1,2,1}, //* 14
			{5,1,1,1,0,2,1,1,2,1}, //* 15
			{5,1,1,1,0,2,1,1,3,1}, //* 16
			{6,1,1,1,0,2,1,1,3,1}, //* 17
			{7,1,1,1,0,2,1,1,3,1}, //* 18
			{8,1,1,1,0,2,1,1,3,1}, //* 19
			{8,1,1,1,0,2,1,1,4,1}, //* 20
			};
	if(n >= 4 && n <= 20 && pt.equals("a")) {
		roleNum = A[n];
		selfAttack = false;
		noAttack = false;
		lack = true;
		reset();
	}
	else if(n >= 4 && n <= 15 && pt.equals("b")) {
		roleNum = B[n];
		selfAttack = false;
		noAttack = false;
		lack = true;
		reset();
	}
	else if(((n >= 4 && n <= 9) || n == 12) && pt.equals("c")) {
		roleNum = C[n];
		selfAttack = false;
		noAttack = false;
		lack = true;
		reset();
	}
	else if(n >= 4 && n <= 20 && pt.equals("d")) {
		roleNum = D[n];
		selfAttack = false;
		noAttack = false;
		lack = true;
		reset();
	}
}
%>

<%-- リセット --%>
<%!
void reset() {
	nowDay = 1;
	maxDay = 1;
	String[] fi = {" "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "};
	filter = fi;
	String[] st = {"生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存"};
	states = st;
	Integer[] sd = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1};
	statedays = sd;
	String[] cs = {" "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "};
	COs = cs;
	Integer[] cod = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1};
	COdays = cod;
	initInfoTarget();
	initInfoResult();
	arrangeTotalHtml = "";
	partners.clear();
	String[] statesBef = {"生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存","生存"};
	statesBefore = statesBef;
	
	int[][] notfil = {
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
			{1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
			};
	notfilter = notfil;
	boolean[] notfilprint = {false,false,false,false,false,false,false,false,false,false};
	notfilterprint = notfilprint;
}

void plreset() {
	String[] resetPl = {"1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20","21"};
	players = resetPl;
}
%>

<%-- initInfo --%>
<%!
void initInfoTarget() {
	targets = new Integer[21][21];
	for(int i = 0; i < 21; i++) {
		Integer[] targetrow = new Integer[21];
		for(int j = 0; j < 21; j++) {
			targetrow[j] = -1;
		}
		targets[i] = targetrow;
	}
}
void initInfoResult() {
	results = new String[21][21];
	for(int i = 0; i < 21; i++) {
		String[] resultrow = new String[21];
		for(int j = 0; j < 21; j++) {
			resultrow[j] = "";
		}
		results[i] = resultrow;
	}
}

boolean isCompInitTargets() {
	if(targets == null) {
		return false;
	}
	for(int i = 0; i < 21; i++) {
		if(targets[i] == null) {
			return false;
		}
	}
	return true;
}

boolean isCompInitResults() {
	if(results == null) {
		return false;
	}
	for(int i = 0; i < 21; i++) {
		if(results[i] == null) {
			return false;
		}
	}
	return true;
}

%>

<%-- updatePlayer --%>
<%!
void updatePlayer() {
	for(int i = 0; i < maxPlayerNum; i++) {
		String plName = request.getParameter("plName_" + (i));
		if(plName != null) {
			plName = plName.replaceAll(":","");
			players[i] = plName;
		}
	}
}
%>

<%-- updateCast --%>
<%!
void updateCast() {
	for(int i = 0; i < rolesNum; i++) {
		String pname = "rt_" + i;
		String ns = request.getParameter(pname);
		if(ns != null && !ns.equals("")) {
			roleNum[i] = Integer.parseInt(ns);
		}
	}
}
%>

<%-- updateFilter --%>
<%!
void updateFilter() {
	for(int i = 0; i < maxPlayerNum; i++) {
		String roleFilter = request.getParameter("roleFilter_" + (i));
		if(roleFilter != null) {
			if(roleFilter.equals("none")) {
				filter[i] = " ";
			}
			else {
				filter[i] = roleFilter;
			}
		}
	}
	for(int r = 0; r < 10; r++) {
		String rolePrintFilter = request.getParameter("printfilter_" + (r));
		if(rolePrintFilter != null) {
			notfilterprint[r] = true;
		}
		else {
			notfilterprint[r] = false;
		}
	}
	for(int i = 0; i < maxPlayerNum; i++) {
		for(int r = 0; r < 10; r++) {
			String npf = request.getParameter("nc_" + i + "_" + r);
			if(npf != null) {
				notfilter[r][i] = 0;
			}
			else {
				notfilter[r][i] = 1;
			}
		}
	}
}
%>

<%-- updateStates --%>
<%!
void updateStates() {
	//* 状態
	for(int i = 0; i < maxPlayerNum; i++) {
		String state = request.getParameter("state_" + (i));
		if(state != null) {
			if(state.equals("none")) {
				states[i] = " ";
			}
			else {
				states[i] = state;
			}
		}
	}
	//* 状態日数
	maxDay = 1;
	for(int i = 0; i < maxPlayerNum; i++) {
		String statedayStr = request.getParameter("stateday_" + i);
		if(statedayStr != null) {
			statedays[i] = Integer.parseInt(statedayStr);
			if(states[i].equals("犠牲") && statedays[i] > maxDay) {
				maxDay = statedays[i];
			}
			if(!states[i].equals("生存") && !states[i].equals("犠牲") && statedays[i] >= maxDay) {
				maxDay = statedays[i] + 1;
			}
		}
	}
	for(int i = 0; i < maxPlayerNum; i++) {
		if(states[i].equals("生存")) {
			statedays[i] = maxDay;
		}
	}
	changeState = changeSelect();
	//System.out.println("\n*" + changeState);
}
%>

<%-- updateComingOut --%>
<%!
void updateComingOut() {
	for(int i = 0; i < maxPlayerNum; i++) {
		String roleCO = request.getParameter("roleCO_" + (i));
		if(roleCO != null) {
			if(roleCO.equals("none")) {
				COs[i] = " ";
			}
			else {
				COs[i] = roleCO;
			}
		}
	}

	//* CO日数
	for(int i = 0; i < maxPlayerNum; i++) {
		String COdayStr = request.getParameter("coday_" + i);
		//out.println(COdayStr);
		if(COdayStr != null && !COdayStr.equals("")) {
			COdays[i] = Integer.parseInt(COdayStr);
		}
	}
}
%>

<%-- updateProperty --%>
<%!
void updateProperty() {
	firstDivine = request.getParameter("fd") != null ? request.getParameter("fd").equals("on") : true;
	selfAttack = request.getParameter("sa") != null ? request.getParameter("sa").equals("on") : false;
	noAttack = request.getParameter("na") != null ? request.getParameter("na").equals("on") : false;
	lack = request.getParameter("lk") != null ? request.getParameter("lk").equals("on") : false;
	isContinue = request.getParameter("ic") != null ? request.getParameter("ic").equals("on") : false;
	notOver = request.getParameter("no") != null ? request.getParameter("no").equals("on") : false;
	outHide = request.getParameterValues("outHide");
}
%>

<%-- updateTime --%>
<%!
void updateTime() {
	String timeStr = request.getParameter("time");
	if(timeStr != null) {
		if(timeStr.equals("夜")) {
			isNight = true;
		}
		else {
			isNight = false;
		}
	}
	//System.out.println("**** " + changeState);
	if(changeState.equals("犠牲")) {
		isNight = false;
	}
	else if(changeState.equals("追放")) {
		isNight = true;
	}
}
%>

<%-- updateInfomation --%>
<%!
void updateInfomation() {
	if(isCompInitTargets()) {
		for(int i = 0; i < 21; i++) {
			for(int d = 0; d < 21; d++) {
				String tarStr = request.getParameter("target_" + i + "_" + d);
				if(tarStr != null) {
					int nv = tarStr.equals("none") ? -1 : Integer.parseInt(tarStr);
					if(nv != -1 && !targets[i][d].equals(nv) && isInfoDay(i, d)) {
						autoDay = true;
					}
					targets[i][d] = nv;
				}
				String resStr = request.getParameter("result_" + i + "_" + d);
				if(resStr != null && !resStr.equals("") && !resStr.equals(results[i][d]) && isInfoDay(i, d)) {
					autoDay = true;
				}
				results[i][d] = resStr;
			}
		}
	}
	if(autoDay && isNight) {
		isNight = false;
	}
}
%>

<%-- updateSelf --%>
<%!
void updateSelf() {
	String self = request.getParameter("self");
	String selfrole = request.getParameter("selfrole");
	//System.out.println(self + " " + selfrole + " : " + commandName);
	if(self == null) {
		partnersHtml = "";
		selfId = -1;
		partners.clear();
		return;
	}
	if(self.equals("none")) {
		partnersHtml = "";
		selfId = -1;
		partners.clear();
		return;
	}
	int i = Integer.parseInt(self);
	selfId = i;
	if(selfrole == null) {
		partnersHtml = "";
		selfRole = " ";
		partners.clear();
		return;
	}
	else if(selfrole.equals("none")) {
		partnersHtml = "";
		selfRole = " ";
		partners.clear();
	}
	else {
		selfRole = selfrole;
	}
	if(selfrole.equals("共有者")) {
		partnerHtml(roleStrToId("共有者"));
	}
	else if(selfrole.equals("人狼")) {
		partnerHtml(roleStrToId("人狼"));
	}
	else if(selfrole.equals("狂信者")) {
		masterHtml(roleStrToId("狂信者"));
	}
	else if(selfrole.equals("背徳者")) {
		masterHtml(roleStrToId("背徳者"));
	}
	else {
		partnersHtml = "";
		partners.clear();
	}
}
%>

<%-- partnerHtml --%>
<%!
void partnerHtml(int r) {
	partnersHtml = rolesStr[r] + "相方 : ";
	for(int i = 0; i < roleNum[r] - 1; i++) {
		partnersHtml += getPlayerSelect("partner_" + i, 98, 0, selfId, 12);
	}
}
void masterHtml(int r) {
	if(r == 0) {
		return;
	}
	partnersHtml = rolesStr[r-1] + " : ";
	for(int i = 0; i < roleNum[r-1]; i++) {
		partnersHtml += getPlayerSelect("partner_" + i, 98, 0, selfId, 12);
	}
}

void updatePartner() {
	partners.clear();
	for(int l = 0;;l++) {
		String p = request.getParameter("partner_" + l);
		if(p == null) {
			return;
		}
		if(p.equals("none")) {
			return;
		}
		int i = Integer.parseInt(p);
		partners.add(i);
	}
}
%>


<%-- outHide内に含まれているか？ --%>
<%!
boolean isOutHide(String role) {
	if(outHide == null) {
		return false;
	}
	for(String s : outHide) {
		if(s.equals(role)) {
			return true;
		}
	}
	return false;
}
%>

<%-- 状態変化に伴う昼夜自動調整 changeSelect() --%>
<%!
String changeSelect() {
	int befVictim = 0, befExpelled = 0, nowVictim = 0, nowExpelled = 0;
	
	for(String s : statesBefore) {
		if(s.equals("犠牲")) {
			befVictim++;
		}
		if(s.equals("追放") || s.equals("毒殺") || s.equals("後追い")) {
			befExpelled++;
		}
	}
	for(String s : states) {
		if(s.equals("犠牲")) {
			nowVictim++;
		}
		if(s.equals("追放") || s.equals("毒殺") || s.equals("後追い")) {
			nowExpelled++;
		}
	}
	String sta = "";
	int changeId = -1, expelledMaxday = 0, victimMaxday = 0;
	for(int s = 0; s < states.length; s++) {
		if(statesBefore[s].equals("追放")) {
			if(expelledMaxday < statedays[s]) {
				expelledMaxday = statedays[s];
			}
		}
		if(statesBefore[s].equals("犠牲")) {
			if(victimMaxday < statedays[s]) {
				victimMaxday = statedays[s];
			}
		}
		if(!statesBefore[s].equals("犠牲") && states[s].equals("犠牲")) {
			changeId = s;
			sta = "犠牲";
		}
		else if(!statesBefore[s].equals("追放") && states[s].equals("追放")) {
			changeId = s;
			sta = "追放";
		}
		else if(!statesBefore[s].equals("毒殺") && states[s].equals("毒殺")) {
			changeId = s;
			sta = "毒殺";
		}
		else if(!statesBefore[s].equals("後追い") && states[s].equals("後追い")) {
			changeId = s;
			sta = "後追い";
		}
	}
	//System.out.println(changeId + " : changeId, " + sta);
	if(changeId != -1) {
		if(maxDay - 2 == victimMaxday && (sta.equals("毒殺") || sta.equals("後追い"))) {
			if(statedays[changeId] > 1) {
				statedays[changeId] -= 1;
				if(maxDay > 1) {
					maxDay -= 1;
					nowDay = maxDay;
					for(int s = 0; s < states.length; s++) {
						if(states[s].equals("生存")) {
							statedays[s] = maxDay;
						}
					}
				}
			}
		}
		//System.out.println(maxDay + ", " + expelledMaxday + ", " + victimMaxday);
		if(maxDay - 3 == expelledMaxday && sta.equals("追放")) {
			
			if(statedays[changeId] > 1) {
				statedays[changeId] -= 1;
				if(maxDay > 1) {
					maxDay -= 1;
					nowDay = maxDay;
					for(int s = 0; s < states.length; s++) {
						if(states[s].equals("生存")) {
							statedays[s] = maxDay;
						}
					}
				}
			}
		}
	}
	//System.out.println("nowVictim : " + nowVictim + ", befVictim : " + befVictim);
	//System.out.println("nowExpelled : " + nowExpelled + ", befExpelled : " + befExpelled);
	for(int i = 0; i < states.length; i++) {
		statesBefore[i] = states[i];
	}
	if(command("整理実行")) {
		return "non";
	}
	if(nowExpelled - befExpelled > 0) {
		return "追放";
	}
	if(nowVictim - befVictim > 0) {
		return "犠牲";
	}
	
	return "non";
}
%>

<%-- pl選択html --%>
<%!
/** pl選択html */
public String getPlayerSelect(String id, int wid, int deadRank, int excludeId, double font) {
	String plSelect = "<select name='" + id + "' id='" + id + "'  style='height:21px; width:" + wid + "px; font-size:" + font + "px;' onchange='this.form.submit()'>";
	plSelect += "<option value='none'> </option>";
	for(int i = 0; i < castNum; i++) {
		String add = "";
		if(request.getParameter(id) != null && !request.getParameter(id).equals("none")) {
			if(i == Integer.parseInt(request.getParameter(id)) && !command("リセット") && !command("読み込み")) {
				add = " selected";
			}
		}
		if(command("読み込み")) {
			if(id.substring(0,4).equals("self") && selfId == i) {
				add = " selected";
			}
			if(id.substring(0,4).equals("part") && partners.contains(i)) {
				add = " selected";
			}
			if(id.substring(0,3).equals("tar")) {
				if(Integer.parseInt(id.split("_")[1]) == -1 || Integer.parseInt(id.split("_")[2]) == -1) {
					
				}
				else if(i == targets[Integer.parseInt(id.split("_")[1])][Integer.parseInt(id.split("_")[2])]) {
					add = " selected";
				}
			}
		}
		if(getDeadRank(i) < deadRank || excludeId == i) {
			continue;
		}
		plSelect += "<option value='" + (i) + "'" + add + ">" + players[i] + "</option>";
	}
	plSelect += "</select>";
	return plSelect;
}

/** target選択html */
public String getTargetSelect(int i, int d, int wid, int deadRank, int excludeId) {
	return getPlayerSelect("target_" + i + "_" + d, wid, deadRank, excludeId);
}

/** pl選択html */
public String getPlayerSelect(String id, int wid, int deadRank, int excludeId) {
	return getPlayerSelect(id, wid, deadRank, excludeId, 10.5);
}

%>

<%-- 役職選択html --%>
<%!
/** 役職選択html */
public String getRoleSelect(String id, boolean isLack, boolean isCO, int wid, int hei, double font) {
	String roleSelect = "<select name='" + id + "' id='" + id + "'  style='height:" + hei + "px; width:" + wid + "px; font-size:" + font + "px;' onchange='this.form.submit()'>";
	roleSelect += "<option value='none'> </option>";
	for(int i = 0; i < rolesStr.length; i++) {
		String add = "";
		if(rolesStr[i].equals(request.getParameter(id)) && !command("リセット") && !command("読み込み")) {
			add = " selected";
		}
		if(command("読み込み")) {
			if(id.substring(0,6).equals("roleCO")) {
				if(COs[Integer.parseInt(id.split("_")[1])].equals(rolesStr[i])) {
					add = " selected";
				}
			}
			if(id.substring(0,6).equals("roleFi")) {
				if(filter[Integer.parseInt(id.split("_")[1])].equals(rolesStr[i])) {
					add = " selected";
				}
			}
			if(id.substring(0,6).equals("selfro")) {
				if(selfRole.equals(rolesStr[i])) {
					add = " selected";
				}
			}
		}
		if(isLack && (rolesStr[i].equals("人狼") || rolesStr[i].equals("妖狐"))) {
			continue;
		}
		if(isCO && (i == 0 || i > 5)) {
			continue;
		}
		if(roleNum[i] == 0) {
			continue;
		}
		roleSelect += "<option value='" + rolesStr[i] + "'" + add + ">" + rolesStr[i] + "</option>";
	}
	roleSelect += "</select>";
	return roleSelect;
}

public String getRoleSelect(String id, boolean isLack, boolean isCO, int wid) {
	return getRoleSelect(id, isLack, isCO, wid, 21);
}

public String getRoleSelect(String id, boolean isLack, boolean isCO, int wid, int hei) {
	return getRoleSelect(id, isLack, isCO, wid, hei, 10.5);
}

%>

<%-- 否定フィルタhtml disitionNotFilter(), disitionNotFilterLabel() --%>
<%!

String disitionNotFilter(int i) {
	String tmp = "";
	for(int r = 0; r < 10; r++) {
		if(notfilterprint[r]) {
			tmp += "";
			String sel = "";
			String cnt = request.getParameter("nc_" + i + "_" + r);
			if("on".equals(cnt) && !command("リセット") && !command("読み込み")) {
				sel = " checked";
				notfilter[r][i] = 1;
			}
			if(filter[i].equals(" ")) {
				tmp += "<td><input type='checkbox' name='nc_" + i + "_" + r + "' id='nc_" + i + "_" + r + "' class='not-candidate' onchange='this.form.submit()' " + sel + "><label for='nc_" + i + "_" + r + "'></label>";
			}
			else {
				tmp += "<td style='background-color: #dddddd;'>";
			}
			tmp += "</td>";
		}
	}
	return tmp;
}

String disitionNotFilterLabel() {
	String tmp = "";
	for(int r = 0; r < 10; r++) {
		if(notfilterprint[r]) {
			tmp += "<td style='width: 19px; background-color: " + roleBackColor[r] + "'><span style='font-size: 11px; font-weight: 588;'>";
			if(rolesStr[r].equals("妖狐") || rolesStr[r].equals("人狼")) {
				tmp += rolesStr[r].substring(1);
			}
			else {
				tmp += rolesStr[r].substring(0,1);
			}
			tmp += "</span></td>";
		}
	}
	return tmp;
}

%>

<%-- 状態選択html --%>
<%!
/** 状態選択html */
public String getStateSelect(String id, boolean isLack, int wid) {
	String[] statesStr = {"生存","犠牲","追放","毒殺","後追い"};
	
	String stateSelect = "";
	String value = "none";
	for(int i = 0; i < statesStr.length; i++) {
		if(!statesStr[i].equals("犠牲") && isLack) {
			continue;
		}
		if(roleNum[roleStrToId("背徳者")] == 0 && statesStr[i].equals("後追い")) {
			continue;
		}
		if(roleNum[roleStrToId("埋毒者")] == 0 && statesStr[i].equals("毒殺")) {
			continue;
		}
		String add = "";
		if(statesStr[i].equals(request.getParameter(id)) && !command("リセット") && !command("読み込み")) {
			add = " selected";
		}
		
		if(command("読み込み")) {
			if(states[Integer.parseInt(id.split("_")[1])].equals(statesStr[i])) {
				add = " selected";
			}
		}
		stateSelect += "<option value='" + statesStr[i] + "'" + add + ">" + statesStr[i] + "</option>";
	}
	stateSelect += "</select>";
	stateSelect = "<select name='" + id + "' id='" + id + "'  style='height:17px; width:" + wid + "px; font-size:10.5px;' onchange='sendWithExtra()'>" + stateSelect;
	changeState = value;
	return stateSelect;
}
%>

<%-- 結果選択html --%>
<%!
/** 結果選択html */
public String getResultSelect(String id) {
	final String[] resultsStr = {"","○","●"};
	String resultSelect = "<select name='" + id + "' id='" + id + "' class='rel' style='height:21px; width:18px; padding: 0px;' onchange='this.form.submit()'>";
	for(int i = 0; i < resultsStr.length; i++) {
		String add = "";
		if(resultsStr[i].equals(request.getParameter(id)) && !command("リセット") && !command("読み込み")) {
			add = " selected";
		}
		if(command("読み込み")) {
			if(id.substring(0,3).equals("res")) {
				if(results[Integer.parseInt(id.split("_")[1])][Integer.parseInt(id.split("_")[2])].equals(resultsStr[i])) {
					add = " selected";
				}
			}
		}
		resultSelect += "<option value='" + resultsStr[i] + "'" + add + ">" + resultsStr[i] + "</option>";
	}
	resultSelect += "</select>";
	return resultSelect;
}
%>

<%-- 昼夜選択html --%>
<%!
/** 昼夜選択html */
public String getTime() {
	String id = "time";
	final String[] timeStr = {"昼","夜"};
	String timeSelect = "<select name='time' id='time' style='height:25px; width:28px;' onchange='this.form.submit()'>";
	for(int i = 0; i < timeStr.length; i++) {
		String add = "";
		if(timeStr[i].equals(request.getParameter(id)) && !command("リセット") && !command("読み込み") && !command("状態変更") && !autoDay) {
			add = " selected";
		}
		if(command("読み込み") || command("状態変更") || autoDay) {
			if(isNight && i == 1) {
				add = " selected";
			}
			if(!isNight && i == 0) {
				add = " selected";
			}
		}
		timeSelect += "<option value='" + timeStr[i] + "'" + add + ">" + timeStr[i] + "</option>";
	}
	timeSelect += "</select>";
	return timeSelect;
}
%>

<%-- 情報選択html String getResult(int i) --%>
<%!
/** pl[i]の結果 */
public String getResult(int i) {
	String str = "";
	if(!COs[i].equals("占い師") && !COs[i].equals("霊能者") && !COs[i].equals("狩人")) {
		str += "<td colspan='" + (2 * nowDay) + "'></td>";
		return str;
	}
	for(int d = 1; d <= nowDay; d++) {
		
		if(COs[i].equals("占い師")) {
			//* 死亡した場合は行動不可
			if(2 * d > getDeadRank(i)) {
				str += "<td colspan='" + (2 * (nowDay - d + 1)) + "'></td>";
				break;
			}
			str += "<td style='width:77px;'>" + getTargetSelect(i, d, 77, 2 * d - 1, i)
				+ "</td><td style='height:6px; padding: 0px;'>" + getResultSelect("result_" + i + "_" + d) + "</td>";
		}
		else if(COs[i].equals("霊能者")) {
			/*
			//* 死亡した場合は行動不可
			if(2 * d + 2 > getDeadRank(i)) {
				str += "<td colspan='" + (2 * (nowDay - d + 1)) + "'></td>";
				break;
			}
			String expelledName = "";
			if(getExpelledId(d) != -1) {
				expelledName = players[getExpelledId(d)];
			}
			str += "<td style='width:77px; font-size:10.5px; padding: 0px;'>" + expelledName + "</td><td style='height:6px; padding: 0px;'>" + getResultSelect("result_" + i + "_" + d) + "</td>";
			//*/
			//* 死亡した場合は行動不可
			if(2 * d > getDeadRank(i)) {
				str += "<td colspan='" + (2 * (nowDay - d + 1)) + "'></td>";
				break;
			}
			if(d == 1) {
				str += "<td colspan='2'>-</td>";
			}
			else {
				String expelledName = "";
				if(getExpelledId(d-1) != -1) {
					expelledName = players[getExpelledId(d-1)];
				}
				str += "<td style='width:77px; font-size:10.5px; padding: 0px;'>" + expelledName + "</td><td style='height:6px; padding: 0px;'>" + getResultSelect("result_" + i + "_" + (d-1)) + "</td>";
				
			}
			
		}
		else if(COs[i].equals("狩人")) {
			//* 死亡した場合は行動不可
			if(2 * d > getDeadRank(i)) {
				str += "<td colspan='" + (2 * (nowDay - d + 1)) + "'></td>";
				break;
			}
			if(d == 1) {
				str += "<td colspan='2'>-</td>";
			}
			else {
				str += "<td colspan='2'>" + getTargetSelect(i, d, 98, 2 * d - 1, i) + "</td>";
			}
		}
	}
	return str;
}

public String getLabelResult() {
	String str = "";
	String bg = isNight
		? "background-color: #2f3b66; color: #ffffff;"
		: "background-color: #fff3c4;";
	for(int d = 1; d <= nowDay; d++) {
		str += "<th colspan='2' style='width:98px; font-size:12px; " + bg + "'>" + d + "日目</th>";
	}
	return str;
}
%>

<%-- deadRank取得 getDeadRank(int i) --%>
<%!
int getDeadRank(int i) {
	String state = states[i];
	int day = statedays[i];
	int time = 0;
	if(state.equals("犠牲")) {
		time = -1;
	}
	if(state.equals("生存")) {
		return 49;
	}
	return 2 * day + time;
}
%>

<%-- 追放者idの取得 getExpelledId(int d) --%>
<%!
int getExpelledId(int d) {
	for(int i = 0; i < maxPlayerNum; i++) {
		if(statedays[i] == d && states[i].equals("追放")) {
			return i;
		}
	}
	return -1;
}
%>

<%-- 文字列からid roleStrToId(String r) --%>
<%!
int roleStrToId(String r) {
	for(int s = 0; s < 10; s++) {
		if(rolesStr[s].equals(r)) {
			return s;
		}
		if(rolesEn[s].equals(r)) {
			return s;
		}
	}
	return -1;
}
%>

<%-- inputテキスト内容を取得 getInput() --%>
<%!
public String getInput() {
	String str = "";
	boolean isf = true;
	//* role
	str += "role=[";
	for(int i = 0; i < roleNum.length; i++) {
		if(roleNum[i] > 0) {
			if(!isf) {
				str += ",";
			}
			isf = false;
			str += rolesEn[i] + ":" + roleNum[i];
		}
	}
	str += "];\n";
	
	
	//* player
	isf = true;
	str += "player=[";
	for(int i = 0; i < castNum; i++) {
		if(!isf) {
			str += ",";
		}
		str += players[i] + ":" + i;
		isf = false;
	}
	str += "];\n";
	
	//* 設定
	if(lack) {
		str += "lackPlayer=" + (castNum - 1) + ";\n";
		lackId = castNum;
		str += "outLackRole=[foxspirit,werewolf,toxic];\n";
		isf = true;
		if(outHide != null) {
			str += "outHideRole=[";
			for(String r : outHide) {
				if(!isf) {
					str += ",";
				}
				isf = false;
				if(r.equals("占い師")) {
					str += "seer";
				}
				if(r.equals("霊能者")) {
					str += "medium";
				}
				if(r.equals("狩人")) {
					str += "bodyguard";
				}
			}
			str += "];\n";
		}
	}
	else {
		lackId = -1;
	}
	if(!firstDivine) {
		str += "firstDivine=false;\n";
	}
	if(selfAttack) {
		str += "selfAttack=true;\n";
	}
	if(noAttack) {
		str += "noAttack=true;\n";
	}
	if(isContinue) {
		str += "isContinue=true;\n";
	}
	
	
	
	maxDay = 1;
	for(int i = 0; i < 21; i++) {
		//System.out.println(i + " : " + statedays[i] + "日目" + states[i] + ", 夜か？ " + isNight);
		if(states[i].equals("生存")) {
			maxDay = statedays[i];
			break;
		}
	}
	
	
	isf = true;
	String firstCurse = "firstVictim=[";
	for(int i = 0; i < castNum; i++) {
		if(states[i].equals("犠牲") && statedays[i] == 1) {
			if(lack && i == castNum - 1) {
				continue;
			}
			if(!isf) {
				firstCurse += ",";
			}
			isf = false;
			firstCurse += i;
		}
	}
	firstCurse += "];\n";
	if(!isf) {
		str += firstCurse;
	}
	
	//* 犠牲者
	int vicMax = isNight ? maxDay - 1 : maxDay;
	//System.out.println("vicMax:" + vicMax + ", isNight:" + isNight + ", maxDay:" + maxDay);
	isf = true;
	str += "victim=[";
	for(int d = 2; d <= vicMax; d++) {
		if(!isf) {
			str += ",";
		}
		isf = false;
		List<Integer> dayvic = new ArrayList<>();
		for(int i = 0; i < 21; i++) {
			if(states[i].equals("犠牲") && statedays[i] == d) {
				dayvic.add(i);
			}
		}
		if(dayvic.size() == 0) {
			str += "{}";
		}
		else {
			boolean isf2 = true;
			str += "{";
			for(Integer n : dayvic) {
				if(!isf2) {
					str += ",";
				}
				isf2 = false;
				str += n;
			}
			str += "}";
		}
	}
	str += "];\n";
	
	
	//* 追放者
	isf = true;
	int expMax = 0;
	str += "expelled=[";
	for(int d = 1; d <= maxDay; d++) {
		if(!isf) {
			str += ",";
		}
		isf = false;
		List<Integer> dayexp = new ArrayList<>();
		for(int i = 0; i < 21; i++) {
			if(states[i].equals("追放") && statedays[i] == d) {
				dayexp.add(i);
			}
		}
		if(dayexp.size() == 1) {
			str += dayexp.get(0);
			expMax = d;
		}
		else if(dayexp.size() == 0 && d == maxDay && d > 1) {
			str = str.substring(0, str.length() - 1);
			break;
		}
		else if(dayexp.size() == 0 && d == maxDay) {
			break;
		}
		else {
			//System.out.println(dayexp.size() + " err : " + d + "-" + maxDay);
		}
	}
	str += "];\n";
	
	//* 毒殺
	String poi = "poisoned=";
	int poid = -1;
	isf = true;
	for(int i = 0; i < castNum; i++) {
		if(states[i].equals("毒殺")) {
			if(statedays[i] == null) {
				break;
			}
			isf = false;
			poi += i;
			poid = statedays[i];
			break;
		}
	}
	poi += ";\n";
	if(!isf) {
		str += poi + "poisonedDay=" + poid + ";\n";
	}
	
	//* 後追い
	String sui = "suicide=[";
	int suid = -1;
	isf = true;
	for(int i = 0; i < castNum; i++) {
		if(states[i].equals("後追い")) {
			if(statedays[i] == null) {
				break;
			}
			if(!isf) {
				sui += ",";
			}
			isf = false;
			sui += i;
			suid = statedays[i];
		}
	}
	sui += "];\n";
	if(!isf) {
		str += sui + "suicideDay=" + suid + ";\n";
	}
	
	//* CO
	List<String> seerCO = new ArrayList<>();
	List<String> mediumCO = new ArrayList<>();
	List<String> bodyguardCO = new ArrayList<>();
	List<String> toxicCO = new ArrayList<>();
	List<String> freemasonCO = new ArrayList<>();
	
	for(int i = 0 ; i < castNum; i++) {
		if(COs[i].equals("占い師")) {
			String co = "seerCO=[" + i + ",{";
			isf = true;
			//System.out.println("vicMax:" + vicMax + ", deadrank:" + getDeadRank(i) + " == 2*d-1");
			for(int d = 1; d <= vicMax && getDeadRank(i) > 2 * d - 1; d++) {
				if(!isf) {
					co += ",";
				}
				isf = false;
				if(results[i][d] == null || targets[i][d] == null) {
					co += "-";
				}
				else if(targets[i][d] == -1) {
					co += "-";
				}
				else if(results[i][d].equals("○")) {
					co += targets[i][d] + ":false";
				}
				else if(results[i][d].equals("●")) {
					co += targets[i][d] + ":true";
				}
				else {
					co += "-";
				}
			}
			if(isf) { co += "-"; }
			co += "}," + COdays[i] + "];\n";
			seerCO.add(co);
			
		}
		if(COs[i].equals("霊能者")) {
			String co = "mediumCO=[" + i + ",{";
			isf = true;
			for(int d = 1; d <= vicMax - 1 && getDeadRank(i) > 2 * d + 1; d++) {
				if(!isf) {
					co += ",";
				}
				isf = false;
				if(results[i][d] == null) {
					co += "-";
				}
				else if(results[i][d].equals("○")) {
					co += "false";
				}
				else if(results[i][d].equals("●")) {
					co += "true";
				}
				else {
					co += "-";
				}
			}
			co += "}," + COdays[i] + "];\n";
			mediumCO.add(co);
		}
		if(COs[i].equals("狩人")) {
			String co = "bodyguardCO=[" + i + ",{";
			isf = true;
			for(int d = 2; d <= vicMax && getDeadRank(i) > 2 * d - 1; d++) {
				if(!isf) {
					co += ",";
				}
				isf = false;
				if(targets[i][d] == null || targets[i][d] == -1) {
					co += "-";
				}
				else {
					co += targets[i][d];
				}
			}
			co += "}," + COdays[i] + "];\n";
			bodyguardCO.add(co);
		}
		if(COs[i].equals("埋毒者")) {
			String co = "toxicCO=[" + i + "," + COdays[i] + "];\n";
			toxicCO.add(co);
		}
		if(COs[i].equals("共有者")) {
			freemasonCO.add(i + "");
		}
	}
	
	for(String c : seerCO) {
		str += c;
	}
	for(String c : mediumCO) {
		str += c;
	}
	for(String c : bodyguardCO) {
		str += c;
	}
	for(String c : toxicCO) {
		str += c;
	}
	if(freemasonCO.size() > 0) {
		isf = true;
		str += "freemasonCO=[";
		for(String c : freemasonCO) {
			if(!isf) {
				str += ",";
			}
			isf = false;
			str += c;
		}
		str += "];\n";
	}
	
	//* 役職フィルタ
	for(int i = 0; i < castNum; i++) {
		if(filter[i] == null) {
			continue;
		}
		for(int r = 0; r < 10; r++) {
			if(filter[i].equals(rolesStr[r])) {
				str += rolesEn[r] + "=" + i + ";\n";
			}
		}
		if(filter[i].equals(" ")) {
			for(int r = 0; r < 10; r++) {
				if(notfilter[r][i] == 0) {
					str += "no-" + rolesEn[r] + "=" + i + ";\n";
				}
			}
		}
	}
	//System.out.println(str);
	return str;
}
%>

<%-- inputテキスト内容からデータを取得 readInput(boolean ch) --%>
<%!
void readInput(boolean ch) {
	boolean hasError = false;
	if(isOneBased(fileContent)) { fileContent = shiftFileIds(fileContent, -1); }
	String[] lines = fileContent.split("\n");
	reset();
	int[] resetRole = {0,0,0,0,0,0,0,0,0,0};
	roleNum = resetRole;
	int poisonedt = -1;
	List<Integer> suicidest = new ArrayList<>();
	int expDay = 1;
	int vicDay = 1;
	
	for(String line : lines) {
		try {
			//System.out.println(line);
			String label = line.split("=")[0];
			String detail = line.split("=")[1];
			detail = detail.substring(0, detail.length()-2);
			//System.out.println(label + " : " + detail);
			if(label.substring(0,4).equals("//**")) {
				continue;
			}
			else if(label.substring(0,3).equals("//*")) {
				int roleId = roleStrToId(label.substring(3));
				int id = Integer.parseInt(detail);
				if(id > 21) { throw new Exception("仲間プレイヤーのidが21を超えてます"); }
				if(id != -1) {
					partners.add(id);
				}
			}
			else if(label.equals("role")) {
				int casts = 0;
				String[] castdata = detail.substring(1, detail.length()-1).split(",");
				for(String roleInfo : castdata) {
					String role = roleInfo.split(":")[0];
					int num = Integer.parseInt(roleInfo.split(":")[1]);
					roleNum[roleStrToId(role)] = num;
					casts += num;
				}
				castNum = casts;
				//for(int r = 0; r < 10; r++) { System.out.print(rolesStr[r] + ":" + roleNum[r] + ", "); } System.out.println(" " + casts);
			}
			else if(label.equals("player")) {
				String[] resetPl = {"1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20","21"};
				players = resetPl;
				String[] pldata = detail.substring(1, detail.length()-1).split(",");
				for(String plInfo : pldata) {
					String name = plInfo.split(":")[0];
					int id = Integer.parseInt(plInfo.split(":")[1]);
					players[id] = name;
				}
				//for(int r = 0; r < 21; r++) { System.out.print(r + ":" + players[r] + ", "); } System.out.println();
			}
			else if(label.equals("lackPlayer")) {
				int lackpl = Integer.parseInt(detail);
				if(lackpl != castNum - 1) { throw new Exception("欠けプレイヤーは最後に指定する必要があります" + lackpl + "," + castNum); }
				lackId = lackpl;
				lack = true;
				states[lackId] = "犠牲";
				statedays[lackId] = 1;
				//System.out.println("* 欠け = " + players[lackId] + lack);
			}
			else if(label.equals("firstVictim")) {
				if(detail.substring(1, detail.length()-1).equals("")) { continue; }
				String[] str = detail.substring(1, detail.length()-1).split(",");
				for(String s : str) {
					states[Integer.parseInt(s)] = "犠牲";
					statedays[Integer.parseInt(s)] = 1;
				}
			}
			else if(label.equals("selfAttack") && detail.equals("true")) {
				selfAttack = true;
			}
			else if(label.equals("noAttack") && detail.equals("true")) {
				noAttack = true;
			}
			else if(label.equals("isContinue") && detail.equals("true")) {
				isContinue = true;
			}
			else if(label.equals("outHideRole")) {
				if(detail.substring(1, detail.length()-1).equals("")) { continue; }
				String[] hide = detail.substring(1, detail.length()-1).split(",");
				for(int i = 0; i < hide.length; i++) {
					hide[i] = rolesStr[roleStrToId(hide[i])];
				}
				outHide = hide;
			}
			else if(label.equals("victim")) {
				if(detail.substring(1, detail.length()-1).equals("")) { continue; }
				
				String[] dayvics = detail.split("\\{");
				for(int s = 1; s < dayvics.length; s++) {
					dayvics[s] = dayvics[s].substring(0, dayvics[s].length() - 2);
					if(dayvics[s].equals("")) {
						continue;
					}
					String[] vics = dayvics[s].split(",");
					for(String vic : vics) {
						states[Integer.parseInt(vic)] = "犠牲";
						statedays[Integer.parseInt(vic)] = s+1;
					}
				}
				vicDay = dayvics.length+1;
			}
			else if(label.equals("expelled")) {
				if(detail.substring(1, detail.length()-1).equals("")) { continue; }
				String[] exps = detail.substring(1, detail.length()-1).split(",");
				int d = 1;
				for(String exp : exps) {
					states[Integer.parseInt(exp)] = "追放";
					statedays[Integer.parseInt(exp)] = d;
					d++;
				}
				maxDay = d; expDay = d;
			}
			else if(label.equals("poisoned")) {
				states[Integer.parseInt(detail)] = "毒殺";
				poisonedt = Integer.parseInt(detail);
			}
			else if(label.equals("suicide")) {
				if(detail.substring(1, detail.length()-1).equals("")) { continue; }
				String[] suis = detail.substring(1, detail.length()-1).split(",");
				for(String sui : suis) {
					states[Integer.parseInt(sui)] = "後追い";
					suicidest.add(Integer.parseInt(sui));
				}
			}
			else if(label.equals("seerCO")) { 
				String copl = detail.substring(1, detail.length()-1).split("\\{")[0];
				copl = copl.substring(0,copl.length()-1);
				String res = detail.substring(1, detail.length()-1).split("\\{")[1].split("\\}")[0];
				//System.out.println(res);
				String coday = detail.substring(1, detail.length()-1).split("\\{")[1].split("\\}")[1].substring(1);
				COs[Integer.parseInt(copl)] = "占い師";
				COdays[Integer.parseInt(copl)] = Integer.parseInt(coday);
				if(res.equals("")) { continue; }
				String[] resInfo = res.split(",");
				int d = 1;
				for(String dayresInfo : resInfo) {
					//System.out.println("*[]" + dayresInfo);
					if(dayresInfo.equals("-")) { d++; continue; }
					int tarId = Integer.parseInt(dayresInfo.split(":")[0]);
					if(dayresInfo.split(":")[1].equals("true")) {
						targets[Integer.parseInt(copl)][d] = tarId;
						results[Integer.parseInt(copl)][d] = "●";
					}
					else if(dayresInfo.split(":")[1].equals("false")){
						targets[Integer.parseInt(copl)][d] = tarId;
						results[Integer.parseInt(copl)][d] = "○";
					}
					else { throw new Exception("占い結果がおかしい"); }
					d++;
				}
			}
			else if(label.equals("mediumCO")) {
				String copl = detail.substring(1, detail.length()-1).split("\\{")[0];
				copl = copl.substring(0,copl.length()-1);
				String res = detail.substring(1, detail.length()-1).split("\\{")[1].split("\\}")[0];
				//System.out.println(res);
				String coday = detail.substring(1, detail.length()-1).split("\\{")[1].split("\\}")[1].substring(1);
				COs[Integer.parseInt(copl)] = "霊能者";
				COdays[Integer.parseInt(copl)] = Integer.parseInt(coday);
				if(res.equals("")) { continue; }
				String[] resInfo = res.split(",");
				int d = 1;
				for(String dayresInfo : resInfo) {
					if(dayresInfo.equals("-")) { d++; continue; }
					//System.out.println("*[]" + dayresInfo);
					if(dayresInfo.equals("true")) {
						results[Integer.parseInt(copl)][d] = "●";
					}
					else if(dayresInfo.equals("false")){
						results[Integer.parseInt(copl)][d] = "○";
					}
					else { throw new Exception("霊能結果がおかしい"); }
					d++;
				}
			}
			else if(label.equals("bodyguardCO")) { 
				String copl = detail.substring(1, detail.length()-1).split("\\{")[0];
				copl = copl.substring(0,copl.length()-1);
				String res = detail.substring(1, detail.length()-1).split("\\{")[1].split("\\}")[0];
				//System.out.println(res);
				String coday = detail.substring(1, detail.length()-1).split("\\{")[1].split("\\}")[1].substring(1);
				COs[Integer.parseInt(copl)] = "狩人";
				COdays[Integer.parseInt(copl)] = Integer.parseInt(coday);
				if(res.equals("")) { continue; }
				String[] resInfo = res.split(",");
				int d = 2;
				for(String dayresInfo : resInfo) {
					//System.out.println("*[]" + dayresInfo);
					if(dayresInfo.equals("-")) { d++; continue; }
					int tarId = Integer.parseInt(dayresInfo);
					targets[Integer.parseInt(copl)][d] = tarId;
					d++;
				}
			}
			else if(label.equals("toxicCO")) { 
				String[] coInfo = detail.substring(1, detail.length()-1).split(",");
				COs[Integer.parseInt(coInfo[0])] = "埋毒者";
				COdays[Integer.parseInt(coInfo[0])] = Integer.parseInt(coInfo[1]);
			}
			else if(label.equals("freemasonCO")) { 
				String[] coInfo = detail.substring(1, detail.length()-1).split(",");
				for(String co : coInfo) {
					COs[Integer.parseInt(co)] = "共有者";
				}
			}
			else {
				for(String r : rolesEn) {
					if(label.equals(r)) {
						int id = Integer.parseInt(detail);
						filter[id] = rolesStr[roleStrToId(r)];
					}
				}
			}
			
		} catch(Exception e) {
			hasError = true;
			//System.out.println("======" + e);
			//e.printStackTrace();
		}
		
	}
	isNight = vicDay == expDay;
	//System.out.println(vicDay + ", " + expDay);
	
	
	for(String line : lines) {
		try {
			String label = line.split("=")[0];
			String detail = line.split("=")[1];
			detail = detail.substring(0, detail.length()-2);
			//System.out.println(label + " : " + detail);
			if(label.equals("poisonedDay")) {
				for(int i = 0; i < castNum; i++) {
					if(states[i].equals("毒殺")) {
						statedays[i] = Integer.parseInt(detail);
					}
				}
			}
			if(label.equals("suicideDay")) {
				for(int i = 0; i < castNum; i++) {
					if(states[i].equals("後追い")) {
						statedays[i] = Integer.parseInt(detail);
					}
				}
			}
			if(label.substring(0,4).equals("//**")) {
				int roleId = roleStrToId(label.substring(4));
				int id = Integer.parseInt(detail);
				if(id > 21) { throw new Exception("自身プレイヤーのidが21を超えてます"); }
				selfRole = rolesStr[roleId];
				selfId = id;
				//System.out.println("****************************" + roleId + "," + id);
				//*
				if(ch) {
					partnersHtml = "";
					if(selfRole.equals("共有者")) {
						partnerHtml(roleStrToId("共有者"));
					}
					else if(selfRole.equals("人狼")) {
						partnerHtml(roleStrToId("人狼"));
					}
					else if(selfRole.equals("狂信者")) {
						masterHtml(roleStrToId("狂信者"));
					}
					else if(selfRole.equals("背徳者")) {
						masterHtml(roleStrToId("背徳者"));
					}
					else {
						partnersHtml = "";
						partners.clear();
					}
				}
				//*/
				//System.out.println("* self = " + players[id] + ":" + selfRole);
			}
		  } catch(Exception e) {
			e.printStackTrace();
	 	 }
	 err = hasError;
	}
}
%>

<%-- dataの整形 refactData(String[][] data) --%>
<%!
String[][] refactData(String[][] data) {
	final Integer[] changeRoleIds = {0,1,2,3,9,4,7,8,5,6};
	Integer[] labelFirst = {0,0,0,0,0,0,0,0,0,0};
	int it = 0;
	for(int r = 0; r < 10; r++) {
		labelFirst[r] = it;
		it += roleNum[changeRoleIds[r]];
	}
	
	int to4 = roleNum[roleStrToId("村人")] + roleNum[roleStrToId("占い師")] + roleNum[roleStrToId("霊能者")] + roleNum[roleStrToId("狩人")];
	int towerewolf = to4 + roleNum[roleStrToId("共有者")];
	int tofox = towerewolf + roleNum[roleStrToId("人狼")] + roleNum[roleStrToId("狂信者")];
	int toimmoralist = tofox + roleNum[roleStrToId("妖狐")];
	int totoxic = toimmoralist + roleNum[roleStrToId("背徳者")];
	String[][] newData = new String[castNum][castNum];
	for(int i = 0; i < castNum; i++) {
		String[] row = new String[castNum];
		int c = 0;
		for(int r = 0; r < to4; r++) {
			row[c] = data[i][r];
			c++;
		}
		// toxic
		for(int r = totoxic; r < castNum; r++) {
			row[c] = data[i][r];
			c++;
		}
		// freemason
		for(int r = to4; r < towerewolf; r++) {
			row[c] = data[i][r];
			c++;
		}
		// fox / immoralist
		for(int r = tofox; r < totoxic; r++) {
			row[c] = data[i][r];
			c++;
		}
		// werewolf / fanatic
		for(int r = towerewolf; r < tofox; r++) {
			row[c] = data[i][r];
			c++;
		}
		//row[to4] = data[i][c];
		newData[i] = row;
	}
	
	return newData;
}
%>

<%-- 整理実行 executeArrangement() --%>
<%!
void executeArrangement() {
	String filterContent = "";
	for(int i = 0; i < castNum; i++) {
		if(!filter[i].equals(" ")) {
			if(filterContent.equals("")) {
				filterContent += "<span style='font-size: 14px; color: #222222;'>　　フィルタ [";
			}
			filterContent += players[i] + "<span style='color: " + roleColor[roleStrToId(filter[i])] + "; font-weight: 588;'>" + filter[i] + "</span>, ";
		}
	}
	if(!filterContent.equals("")) {
		filterContent = filterContent.substring(0, filterContent.length()-2);
		filterContent += "]</span>";
	}
	//arrangeTotalHtml = printInputHtml() + "<br>";
	arrangeTotalHtml = "<div class='tab-panel'><span class='tab-title'>入力情報</span>" + printInputHtml() + "</div>";
	String ee = errors();
	if(err) {
		arrangeTotalHtml += "<span style='color: red; font-weight: bold; font-size:18px;'>" + ee + "</span>";
		return;
	}
	String[][] total = refactData(solveData(getInput(), notOver));
	List<LinkResult.View> views = lastResult.views;
	if(lastResult.isBankruptcy) {
		arrangeTotalHtml += "<span style='color: red; font-weight: bold; font-size:19px;'>その組み合わせは存在しない</span>" + filterContent;
		return;
	}
	//* 自視点
	if(selfId != -1 && roleStrToId(selfRole) != -1) {
		int ri = roleStrToId(selfRole);
		String input = getInput() + rolesEn[ri] + "=" + selfId + ";\n";
		//System.out.println("***********\n" + input + "***********");
		//* 真役職視点
		int rip = -1;
		String add = "";
		boolean isf = true;
		if(partners.size() > 0) {
			if(selfRole.equals("共有者")) {
				rip = roleStrToId("共有者");
				add += " 　(<span style='color: " + roleColor[roleStrToId("共有者")] + "; font-weight: 588;'>相方共有者</span> : ";
			}
			if(selfRole.equals("人狼")) {
				rip = roleStrToId("人狼");
				add += " 　(<span style='color: " + roleColor[roleStrToId("人狼")] + "; font-weight: 588;'>相方人狼</span> : ";
			}
			if(selfRole.equals("狂信者")) {
				rip = roleStrToId("人狼");
				add += " 　(<span style='color: " + roleColor[roleStrToId("人狼")] + "; font-weight: 588;'>人狼</span> : ";
			}
			if(selfRole.equals("背徳者")) {
				rip = roleStrToId("妖狐");
				add += " 　(<span style='color: " + roleColor[roleStrToId("妖狐")] + "; font-weight: 588;'>妖狐</span> : ";
			}
			for(Integer p : partners) {
				if(!isf) {
					add += ",   ";
				}
				isf = false;
				add += players[p];
				input += rolesEn[rip] + "=" + p + ";\n";
			}
			add += ")  ";
		}
		String[][] data = refactData(solveData(input, notOver));
		if(lastResult.isBankruptcy) {
			//arrangeTotalHtml += "<br><span style='color: red; font-weight: bold; font-size:19px;'>"+ selfRole + ":" + players[selfId] + add + "視点は存在しない</span><br>" + filterContent;
			
		}
		else {
			String selfRoletitle = "<span style='color: " + roleColor[roleStrToId(selfRole)] + "; font-weight: 588;'>" + selfRole + "</span>";
			arrangeTotalHtml += getArrangeHtml("真役職<span style='font-size: 16px;'> → " + selfRoletitle + " : " + players[selfId] + add + "　視点</span>", data);
		}
		
		//* 人外のとき主張役職視点
		if(selfRole.equals("人狼") || selfRole.equals("狂信者") || selfRole.equals("妖狐") || selfRole.equals("背徳者")) {
			String pretend = "";
			String pretendstr = "";
			if(COs[selfId] == null) {
				pretend = rolesEn[0];
				pretendstr = rolesStr[0];
			}
			// COなし
			else if(COs[selfId].equals("") || COs[selfId].equals(" ") || COs[selfId].equals("none")) {
				pretend = rolesEn[0];
				pretendstr = rolesStr[0];
				List<String> roleCand = new ArrayList<>();
				String[] rolelab = getLabelRole();
				for(int r = 0; r < data.length; r++) {
					if(rolelab[r].equals("共有者") || rolelab[r].equals("妖狐") || rolelab[r].equals("人狼")) {
						break;
					}
					if(!total[selfId][r].equals("×")) {
						if(!roleCand.contains(rolelab[r])) {
							roleCand.add(rolelab[r]);
						}
					}
				}
				
				for(String rolep : roleCand) {
					pretendstr = rolep;
					pretend = rolesEn[roleStrToId(rolep)];
					input = getInput() + pretend + "=" + selfId + ";\n";
					data = refactData(solveData(input, notOver));
					if(lastResult.isBankruptcy) {
						//arrangeTotalHtml += "<br><span style='color: red; font-weight: bold; font-size:19px;'>" + "主張役職 → " + pretendstr + ":" + players[selfId] + "視点は存在しない</span>" + filterContent + "<br>";
					}
					else {
						pretendstr = "<span style='color: " + roleColor[roleStrToId(pretendstr)] + "; font-weight: 588;'>" + pretendstr + "</span>";
						arrangeTotalHtml += getArrangeHtml("主張役職<span style='font-size: 16px;'> → " + pretendstr + " : " + players[selfId] + "　" + "視点</span>", refactData(solveData(input, notOver)));
					}
				}
			}
			// COあり
			else {
				pretend = rolesEn[roleStrToId(COs[selfId])];
				pretendstr = COs[selfId];
				input = getInput() + pretend + "=" + selfId + ";\n";
				data = refactData(solveData(input, notOver));
				if(lastResult.isBankruptcy) {
					//arrangeTotalHtml += "<br><span style='color: red; font-weight: bold; font-size:19px;'>" + "主張役職 → " + pretendstr + ":" + players[selfId] + "視点は存在しない</span>" + filterContent + "<br>";
				}
				else {
					pretendstr = "<span style='color: " + roleColor[roleStrToId(pretendstr)] + "; font-weight: 588;'>" + pretendstr + "</span>";
					arrangeTotalHtml += getArrangeHtml("主張役職<span style='font-size: 16px;'> → " + pretendstr + " : " + players[selfId] + "　" + "視点</span>", refactData(solveData(input, notOver)));
				}
			}
		}
	}
	// プレイヤーのみ指定
	else if(selfId != -1) {
		arrangeTotalHtml += getArrangeHtml("全体", refactData(solveData(getInput(), notOver)));
		arrangeTotalHtml += viewsHtml(views);
		String input = getInput();
		String pretend = "";
		String pretendstr = "";
		List<String> roleCand = new ArrayList<>();
		String[] rolelab = getLabelRole();
		for(int r = 0; r < total.length; r++) {
			if(rolelab[r].equals("妖狐") || rolelab[r].equals("人狼")) {
				break;
			}
			if(!total[selfId][r].equals("×")) {
				if(!roleCand.contains(rolelab[r])) {
					roleCand.add(rolelab[r]);
				}
			}
		}
		
		for(String rolep : roleCand) {
			pretendstr = rolep;
			pretend = rolesEn[roleStrToId(rolep)];
			input = getInput() + pretend + "=" + selfId + ";\n";
			String[][] data = refactData(solveData(input, notOver));
			if(lastResult.isBankruptcy) {
				//arrangeTotalHtml += "<br><span style='color: red; font-weight: bold; font-size:19px;'>" + "主張役職 → " + pretendstr + ":" + players[selfId] + "視点は存在しない</span>" + filterContent + "<br>";
			}
			else {
				pretendstr = "<span style='color: " + roleColor[roleStrToId(pretendstr)] + "; font-weight: 588;'>" + pretendstr + "</span>";
				arrangeTotalHtml += getArrangeHtml("主張役職<span style='font-size: 16px;'> → " + pretendstr + " : " + players[selfId] + "　" + "視点</span>", refactData(solveData(input, notOver)));
			}
		}
		return;
	}
	arrangeTotalHtml += getArrangeHtml("全体", refactData(solveData(getInput(), notOver)));
	arrangeTotalHtml += viewsHtml(views);
}
%>

<%!
String shiftNums(String s, int d) {
	Matcher m = Pattern.compile("\\d+").matcher(s);
	StringBuffer sb = new StringBuffer();
	while(m.find()) {
		m.appendReplacement(sb, String.valueOf(Integer.parseInt(m.group()) + d));
	}
	m.appendTail(sb);
	return sb.toString();
}

String shiftFirst(String s, int d) {
	Matcher m = Pattern.compile("\\d+").matcher(s);
	if(m.find()) {
		return s.substring(0, m.start()) + (Integer.parseInt(m.group()) + d) + s.substring(m.end());
	}
	return s;
}

String shiftBeforeColon(String s, int d) {
	Matcher m = Pattern.compile("(\\d+)(?=:)").matcher(s);
	StringBuffer sb = new StringBuffer();
	while(m.find()) {
		m.appendReplacement(sb, String.valueOf(Integer.parseInt(m.group(1)) + d));
	}
	m.appendTail(sb);
	return sb.toString();
}

String shiftPlayers(String body, int d) {
	if(body.trim().equals("")) { return body; }
	String[] items = body.split(",", -1);
	StringBuilder sb = new StringBuilder();
	for(int i = 0; i < items.length; i++) {
		if(i > 0) { sb.append(","); }
		String it = items[i];
		int c = it.lastIndexOf(':');
		if(c >= 0) {
			try {
				it = it.substring(0, c + 1) + (Integer.parseInt(it.substring(c + 1).trim()) + d);
			} catch(NumberFormatException e) { }
		}
		sb.append(it);
	}
	return sb.toString();
}

String shiftValue(String label, String val, int d) {
	String base = label;
	if(base.startsWith("//**")) { base = base.substring(4); }
	else if(base.startsWith("//*")) { base = base.substring(3); }
	else if(base.startsWith("no-")) { base = base.substring(3); }

	if(label.equals("player")) {
		if(val.startsWith("[") && val.endsWith("]")) {
			return "[" + shiftPlayers(val.substring(1, val.length() - 1), d) + "]";
		}
		return val;
	}
	if(label.equals("lackPlayer") || label.equals("poisoned")
		|| label.equals("firstVictim") || label.equals("victim") || label.equals("expelled")
		|| label.equals("suicide") || label.equals("freemasonCO")) {
		return shiftNums(val, d);
	}
	if(label.equals("seerCO") || label.equals("mediumCO") || label.equals("bodyguardCO")) {
		int o = val.indexOf('{'), c = val.indexOf('}');
		if(o < 0 || c < o) { return val; }
		String head = shiftFirst(val.substring(0, o), d);
		String inner = val.substring(o + 1, c);
		if(label.equals("seerCO")) { inner = shiftBeforeColon(inner, d); }
		else if(label.equals("bodyguardCO")) { inner = shiftNums(inner, d); }
		return head + "{" + inner + "}" + val.substring(c + 1);
	}
	if(label.equals("toxicCO")) {
		return shiftFirst(val, d);
	}
	if(roleStrToId(base) != -1) {
		return shiftNums(val, d);
	}
	return val;
}

String shiftFileIds(String text, int d) {
	String[] lines = text.split("\n", -1);
	StringBuilder out = new StringBuilder();
	for(int n = 0; n < lines.length; n++) {
		String line = lines[n];
		String cr = "";
		if(line.endsWith("\r")) { cr = "\r"; line = line.substring(0, line.length() - 1); }
		int eq = line.indexOf('=');
		if(eq > 0) {
			String label = line.substring(0, eq);
			String val = line.substring(eq + 1);
			String semi = "";
			if(val.endsWith(";")) { semi = ";"; val = val.substring(0, val.length() - 1); }
			line = label + "=" + shiftValue(label, val, d) + semi;
		}
		out.append(line).append(cr);
		if(n < lines.length - 1) { out.append("\n"); }
	}
	return out.toString();
}

boolean isOneBased(String t) {
	for(String l : t.split("\n")) {
		if(l.trim().startsWith("idBase=1")) { return true; }
	}
	return false;
}
%>

<%-- ダウンロード downloadInput() --%>
<%!
String downloadInput() {
	return "idBase=1;\n" + shiftFileIds(downloadInputRaw(), 1);
}

String downloadInputRaw() {
	String str = getInput();
	//
	if(selfRole == null) {
		return str;
	}
	
	//* 自視点
	if(selfId != -1 && !selfRole.equals(" ")) {
		if(selfRole.equals("none")) {
			return str;
		}
		int ri = roleStrToId(selfRole);
		String input = getInput() + "//**" + rolesEn[ri] + "=" + selfId + ";\n";
		int rip = -1;
		if(partners.size() > 0) {
			if(selfRole.equals("共有者")) {
				rip = roleStrToId("共有者");
			}
			if(selfRole.equals("人狼")) {
				rip = roleStrToId("人狼");
			}
			if(selfRole.equals("狂信者")) {
				rip = roleStrToId("人狼");
			}
			if(selfRole.equals("背徳者")) {
				rip = roleStrToId("妖狐");
			}
			for(Integer p : partners) {
				if(rip != -1) {
					input += "//*" + rolesEn[rip] + "=" + p + ";\n";
				}
			}
		}
		return input;
	}
	return str;
}


String downloadSampleInput() {
	String text = "idBase=1;\n";
	text += "role=[villager:1,seer:1,medium:1,bodyguard:1,freemason:2,toxic:1,werewolf:3,fanatic:1,foxspirit:1,immoralist:1];\n";
	text += "player=[1.狩人さん:1,2.共有者2さん:2,3.狂信者さん:3,4.妖狐さん:4,5.人狼1さん:5,6.村人さん:6,7.背徳者さん:7,8.人狼3さん:8,9.埋毒者さん:9,10.共有者1さん:10,11.人狼2さん:11,12.霊能者さん:12,13.占い師さん:13];\n\n";
	text += "lackPlayer=13;\n";
	text += "outLackRole=[foxspirit,werewolf,toxic];\n";
	text += "victim=[{8,9},{1},{},{7}];\n";
	text += "expelled=[5,12,6,3,11];\n";
	text += "seerCO=[3,{6:true,11:false,7:true,4:false},1];\n";
	text += "seerCO=[4,{5:true,9:false,1:false,7:false,11:true},1];\n";
	text += "seerCO=[8,{7:false},1];\n";
	text += "mediumCO=[12,{true},1];\n";
	text += "mediumCO=[5,{},1];\n";
	text += "bodyguardCO=[7,{2,1,4},3];\n";
	text += "freemasonCO=[2,10];\n";
	return text;
}

%>

<%-- 入力表示 printInputHtml() --%>
<%!
String printInputHtml() {
	String str = "";
	boolean isf = true;
	str += "<br><span style='font-size:15.4px;'>【配役】 ";
	for(int r = 0; r < rolesNum; r++) {
		String color = "";
		if(r < 6) { color = "green"; }
		else if(r < 8) { color = "blue"; }
		else { color = "red"; }
		if(roleNum[r] > 0) {
			str += "<span class='" + color + "'>" + rolesStr[r] + roleNum[r] + " </span>";
		}
	}
	str += "  　[ " + castNum + "人 ]</span><br>";
	str += "<span style='font-size:12px;'>　　　 　自噛み";
	str += selfAttack ? "可能" : "禁止";
	str += "　噛み放棄";
	str += noAttack ? "可能" : "禁止";
	str += isContinue ? "　続行中" : "";
	str += lack ? "　欠けあり" : "　欠けなし";
	str += notOver ? "　乗っ取り考慮なし" : "";
	
	if(lack) {
		str += "　潜伏除外役職 : ";
		str += isOutHide("占い師") ? "占い師  " : "";
		str += isOutHide("霊能者") ? "霊能者  " : "";
		str += isOutHide("狩人") ? "狩人  " : "";
		str += !isOutHide("占い師") && !isOutHide("霊能者") && !isOutHide("狩人") ? "なし" : "";
	}
	
	str += "</span><br>";
	str += "<span style='font-size:13px;'>【プレイヤー】 ";
	for(int i = 0; i < castNum; i++) {
		if(!isf) {
			str += ", ";
		}
		isf = false;
		str += players[i];
		if(lack && castNum - 1 == i) {
			str += "<span style='font-size:12px;'>(欠)</span>";
		}
	}
	str += "</span><span style='font-size:13px;'>";
	
	
	int vicMax = isNight ? maxDay - 1 : maxDay;
	
	
	List<Integer> victims = new ArrayList<>();
	List<Integer> expelleds = new ArrayList<>();
	List<Integer> suicides = new ArrayList<>();
	List<Integer> poisoned = new ArrayList<>();
	List<Integer> alives = new ArrayList<>();
	
	int poiday = -1;
	int suiday = -1;
	for(int i = 0; i < castNum; i++) {
		if(states[i] == null) { continue; }
		else if(states[i].equals("犠牲")) { victims.add(i); }
		else if(states[i].equals("追放")) { expelleds.add(i); }
		else if(states[i].equals("毒殺")) { poisoned.add(i); poiday = statedays[i]; }
		else if(states[i].equals("後追い")) { suicides.add(i); suiday = statedays[i]; }
		else { alives.add(i); }
	}
	
	str += "</span><br><span style='font-size:13px;'>";
	str += "【犠牲】";
	str += lack ? players[castNum-1] + "(初日犠牲者)" : "";
	
	isf = true;
	String firstCurse = lack ? "," : "";
	for(int i = 0; i < castNum; i++) {
		if(states[i].equals("犠牲") && statedays[i] == 1) {
			if(lack && i == castNum - 1) { continue; }
			if(!isf) { firstCurse += ", "; } isf = false;
			firstCurse += players[i];
		}
	}
	if(!isf) { str += firstCurse; }
	
	for(int d = 2; d <= vicMax; d++) {
		str += "→";
		isf = true;
		for(Integer vic : victims) {
			if(statedays[vic] == d) {
				if(!isf) { str += ", "; } isf = false;
				str += players[vic];
			}
		}
		str += isf ? "×" : "";
	}
	str += "<br>【追放】";
	List<Integer> expelledSorted = new ArrayList<>();
	for(int d = 1; d < maxDay; d++) {
		str += "→";
		isf = true;
		for(Integer exp : expelleds) {
			if(statedays[exp] == d) {
				if(!isf) { str += ", "; } isf = false;
				str += players[exp];
				expelledSorted.add(exp);
				if(poiday == d || suiday == d) {
					str += "(";
					isf = true;
					if(poiday == d) {
						str += "毒殺:" + players[poisoned.get(0)];
						isf = false;
					}
					if(suiday == d) {
						if(!isf) { str += ", "; }
						isf = true;
						str += "後追い:";
						for(Integer sui : suicides) {
							if(!isf) { str += ", "; } isf = false;
							str += players[sui];
						}
					}
					str += ")";
				}
			}
		}
		str += isf ? "×" : "";
	}
	str += "<br>【生存】";
	isf = true;
	for(Integer al : alives) {
		if(!isf) { str += ", "; } isf = false;
		str += players[al];
	}
	str += "　　(残" + alives.size() + "人)<br>";
	
	
	List<String> seers = new ArrayList<>();
	List<String> mediums = new ArrayList<>();
	List<String> bodyguards = new ArrayList<>();
	List<String> toxics = new ArrayList<>();
	String freemasons = "<span style='color: " + roleColor[roleStrToId("共有者")] + "; font-weight: bold;'>　共有者CO</span>　";
	isf = true;
	for(int i = 0; i < castNum; i++) {
		if(lack && i == castNum - 1 && filter[i].equals("共有者")) {
			if(!isf) {
				freemasons += ", ";
			}
			isf = false;
			freemasons += players[i] + "(欠)";
		}
		if(COs[i] == null) {
			continue;
		}
		if(COs[i].equals("占い師")) {
			String seer = "<span style='color: " + roleColor[roleStrToId("占い師")] + "; font-weight: bold;'>　占い師CO</span>　" + players[i];
			for(int d = 1; d <= vicMax && getDeadRank(i) > 2 * d - 1; d++) {
				seer += "→";
				if(targets[i][d] == null || results[i][d] == null) {
					seer += "×";
				}
				else if(targets[i][d] == -1 || results[i][d].equals("") || results[i][d].equals(" ") || results[i][d].equals("none")) {
					seer += "×";
				}
				else {
					seer += players[targets[i][d]] + results[i][d];
				}
			}
			seer += " [" + COdays[i] + "dCO]<br>";
			seers.add(seer);
		}
		if(COs[i].equals("霊能者")) {
			String medium = "<span style='color: " + roleColor[roleStrToId("霊能者")] + "; font-weight: bold;'>　霊能者CO</span>　" + players[i];
			for(int d = 1; d <= vicMax - 1 && getDeadRank(i) > 2 * d + 1; d++) {
				medium += "→";
				if(results[i][d] == null) {
					medium += "×";
				}
				else if(results[i][d].equals("") || results[i][d].equals(" ") || results[i][d].equals("none")) {
					medium += "×";
				}
				else {
					medium += players[expelledSorted.get(d-1)] + results[i][d];
				}
			}
			medium += " [" + COdays[i] + "dCO]<br>";
			mediums.add(medium);
		}
		if(COs[i].equals("狩人")) {
			String bodyguard = "<span style='color: " + roleColor[roleStrToId("狩人")] + "; font-weight: bold;'>　　狩人CO</span>　" + players[i];
			for(int d = 2; d <= vicMax && getDeadRank(i) > 2 * d - 1; d++) {
				bodyguard += "→";
				if(targets[i][d] == null) {
					bodyguard += "×";
				}
				else if(targets[i][d] == -1) {
					bodyguard += "×";
				}
				else {
					bodyguard += players[targets[i][d]] + "護衛";
				}
			}
			bodyguard += " [" + COdays[i] + "dCO]<br>";
			bodyguards.add(bodyguard);
		}
		if(COs[i].equals("共有者")) {
			if(!isf) {
				freemasons += ", ";
			}
			isf = false;
			freemasons += players[i];
		}
		if(COs[i].equals("埋毒者")) {
			String toxic = "<span style='color: " + roleColor[roleStrToId("埋毒者")] + "; font-weight: bold;'>　埋毒者CO</span>　" + players[i];
			toxic += " [" + COdays[i] + "dCO]<br>";
			toxics.add(toxic);
		}
	}
	str += "【CO】" + seers.size() + "-" + mediums.size() + "-" + bodyguards.size() + "-" + toxics.size() + "盤面<br>";
	for(String seer : seers) { str += seer; }
	for(String medium : mediums) { str += medium; }
	for(String bodyguard : bodyguards) { str += bodyguard; }
	for(String toxic : toxics) { str += toxic; }
	if(!isf) { str += freemasons + "\n"; }
	
	str += "</span>";
	
	
	
	return str;
}
%>

<%-- 結果表のhtml getArrangeHtml(String title, String[][] data) --%>
<%!
String getArrangeHtml(String title, String[][] data) {
	String str = "";
	String over = notOver ? "　乗っ取りを考慮しない" : "";
	if(hideStats) {
		str += "<div class='sub-view'><span class='arr-title'>" + title + "</span>";
	}
	else {
		str += "<div class='tab-panel'><span class='tab-title arr-title'>" + title + "</span>";
	}
	int[] st = statsOverride != null ? statsOverride
			: new int[]{lastResult.maxAliveNonVillagers, lastResult.maxAliveWerewolves, lastResult.maxAliveFox, lastResult.maxAliveDisitionNonVillgers};
	str += "<span class='container'><span class='left-table'>";
	str += "<span style='font-size:11.7px; height: 35px;'>　最大生存人外数:<span style='font-size: 14px; font-weight: 539;'> " + st[0]
		+ "</span>　最大生存人狼数:<span style='font-size: 14px; font-weight: 539;'> " + st[1] + "</span>　最大生存妖狐数:<span style='font-size: 14px; font-weight: 539;'> " + st[2]   
		+ "</span>　生存確定人外数:<span style='font-size: 14px; font-weight: 539;'> " + st[3] + "</span>"
		+ over + "</span>";
	str += "";
	
	String filterContent = "";
	for(int i = 0; i < castNum; i++) {
		if(!filter[i].equals(" ")) {
			if(filterContent.equals("")) {
				//filterContent += "<span style='font-size: 12.6px; font-weight: 441;'>　フィルタ [";
			}
			//filterContent += players[i] + "<span style='color: " + roleColor[roleStrToId(filter[i])] + "; font-weight: 588;'>" + filter[i] + "</span>, ";
		}
	}
	if(!filterContent.equals("")) {
		filterContent = filterContent.substring(0, filterContent.length()-2);
		filterContent += "]</span>";
	}
	str += filterContent;
	str += "<br><table class='arranged' style='font-size:12px;'>";
	String[] labels = getTableLabel(data);
	str += "<tr><td></td>";
	for(int i = 0; i < labels.length; i++) {
		str += labels[i];
	}
	str += "<td style='border-top: 0px solid green; border-bottom: 0px solid black;'></td>";
	str += "<td style='width: 35px;'>状態</td><td style='padding: 0px 3px 0px 3px;'>フィルタ</td>";
	str += "<td style='width: 35px;'>CO</td>";
	
	List<Integer> pldi = new ArrayList<>();
	List<Integer> roledi = new ArrayList<>();
	List<Integer> disiNonVillagers = new ArrayList<>();
	int[] pldis = {-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1};
	int[] roledic = {0,0,0,0,0,0,0,0,0,0};
	List<Integer> seerCO = new ArrayList<>();
	List<Integer> mediumCO = new ArrayList<>();
	List<Integer> bodyguardCO = new ArrayList<>();
	for(int i = 0; i < castNum; i++) {
		boolean isNonVillagers = true;
		for(int j = 0; j < data[i].length; j++) {
			if(data[i][j].equals("○")) {
				pldi.add(i);
				roledi.add(j);
				pldis[i] = roleStrToId(getLabelRole()[j]);
				roledic[roleStrToId(getLabelRole()[j])]++;
			}
			
		}
		if(COs[i].equals("占い師")) {
			seerCO.add(i);
		}
		else if(COs[i].equals("霊能者")) {
			mediumCO.add(i);
		}
		else if(COs[i].equals("狩人")) {
			bodyguardCO.add(i);
		}
	}
	if(seerCO.size() > 0) {
		String lab = seerCO.size() == 1 ? "占CO" : "占い師CO";
		str += "<td style='width: 35px;' colspan='" + seerCO.size() + "'>" + lab + "</td>";
	}
	
	if(mediumCO.size() > 0) {
		String lab = mediumCO.size() == 1 ? "霊CO" : "霊能者CO";
		str += "<td style='width: 35px;' colspan='" + mediumCO.size() + "'>" + lab + "</td>";
	}
	
	if(bodyguardCO.size() > 0) {
		String lab = bodyguardCO.size() == 1 ? "狩CO" : "狩人CO";
		str += "<td style='min-width: 35px;' colspan='" + bodyguardCO.size() + "'>" + lab + "</td>";
	}
	
	str += "</tr>";
	
	//* ここから内部
	for(int i = 0; i < castNum; i++) {
		str += "<tr style='font-size:13px;'>";
		String plnames = "";
		String color = "";
		boolean isBankrupt = false;
		if(COs[i] != null) {
			if(roleStrToId(COs[i]) > 0 && roleStrToId(COs[i]) < 6) {
				color = " background-color: " + roleBackColor[roleStrToId(COs[i])] + ";";
			}
		}
		if(lack && i == castNum - 1) {
			if(filter[i].equals("共有者")) {
				color = " background-color: " + roleBackColor[roleStrToId("共有者")] + ";";
			}
			plnames += "<td style='width:77px; height:15px; font-size:11px;" + color + "'>" + players[i] + "(欠)</td>";
		}
		else {
			plnames += "<td style='width:77px; height:16px; font-size:11px;" + color + "'>" + players[i] + "</td>";
		}
		str += plnames;
		
		for(int j = 0; j < data[i].length; j++) {
			color = "";
			if(data[i][j].equals("○")) {
				color = " background-color: " + roleLightColor[roleStrToId(getLabelRole()[j])] + "; font-weight: 882;";
			}
			if(getLabelRole()[j].equals(COs[i])) {
				if(data[i][j].equals("×")) {
					isBankrupt = true;
				}
			}
			str += "<td style='font-size:12px;" + color + "'>" + data[i][j] + "</td>";
		}
		
		String statemark = "-";
		color = "";
		if(states[i].equals("犠牲")) {
			color = " background-color: #dddddd; color: #009114;";
			statemark = statedays[i] + "<span style='font-size: 10px;'>d</span> ▲";
		}if(states[i].equals("追放")) {
			color = " background-color: #dddddd; color: #bb0000;";
			statemark = statedays[i] + "<span style='font-size: 10px;'>d</span> ▼";
		}if(states[i].equals("毒殺")) {
			color = " background-color: #dddddd; color: #550055;";
			statemark = statedays[i] + "<span style='font-size: 10px;'>d</span> ◆";
		}if(states[i].equals("後追い")) {
			color = " background-color: #dddddd; color: #0022aa;";
			statemark = statedays[i] + "<span style='font-size: 10px;'>d</span> ★";
		}
		str += "<td style='width: 14px; border-top: 0px solid green; border-bottom: 0px solid black;'></td><td style='font-size:12px;" + color + "'>" + statemark + "</td><td style='padding: 0px 3px 0px 3px;'>";
		
		if(!filter[i].equals(" ")) {
			str += "<span style='font-size:12px; color: " + roleColor[roleStrToId(filter[i])] + "; font-weight: 588;'>" + filter[i] + "</span>";
		}
		else {
			for(int r = 0; r < 10; r++) {
				if(roleNum[r] > 0 && notfilter[r][i] == 0) {
					String rolestr = r == 6 || r == 8 ? rolesStr[r].substring(1) : rolesStr[r].substring(0,1);
					str += "<span style='font-size:11px;'>×" + rolestr + " </span>";
				}
			}
		}
		str += "</td>";
		
		if(COs[i].equals(" ")) {
			str += "<td>-";
		}
		else {
			color = "font-size:12px; color: " + roleColor[roleStrToId(COs[i])] + "; font-weight: 490;";
			if(isBankrupt) {
				color += " background-color: #f9cccc;";
			}
			str += "<td style='" + color + "'>" + COs[i].substring(0,1) + " " + COdays[i] + "<span style='font-size: 10px;'>d</span>";
		}
		str += "</td>";
		
		for(int s = 0; s < seerCO.size(); s++) {
			int copl = seerCO.get(s);
			String content = "";
			String bor = "";
			if(s > 0) { bor += " border-left: 0.1px solid #cccccc;"; };
			if(s < seerCO.size() - 1) { bor += " border-right: 0.1px solid #cccccc;"; };
			if(i > 0) { bor += " border-top: 0.1px solid #cccccc;"; };
			if(i < castNum - 1) { bor += " border-bottom: 0.1px solid #cccccc;"; };
			color = " ";
			if(i == copl) {
				color += " background-color: " + roleBackColor[roleStrToId("占い師")] + ";";
				content += "[占" + (s+1) + "]";
			}
			else {
				color += " background-color: #f9f0ff;";
				for(int d = 1; d <= maxDay; d++) {
					if(targets[copl][d] == i) {
						if(results[copl][d] == null) {
							continue;
						}
						content = d + "<span style='font-size: 10px;'>d</span> " + results[copl][d];
					}
				}
			}
			str += "<td style='font-size: 12px; width: 35px;" + bor + color + "'>" + content + "</td>";
		}
		for(int s = 0; s < mediumCO.size(); s++) {
			int copl = mediumCO.get(s);
			String content = "";
			String bor = "";
			if(s > 0) { bor += " border-left: 0.1px solid #cccccc;"; };
			if(s < mediumCO.size() - 1) { bor += " border-right: 0.1px solid #cccccc;"; };
			if(i > 0) { bor += " border-top: 0.1px solid #cccccc;"; };
			if(i < castNum - 1) { bor += " border-bottom: 0.1px solid #cccccc;"; };
			color = " ";
			if(i == copl) {
				color += " background-color: " + roleBackColor[roleStrToId("霊能者")] + ";";
				content += "[霊" + (s+1) + "]";
			}
			else {
				color += " background-color: #fff3f5;";
				for(int d = 1; d <= maxDay; d++) {
					if(statedays[i] == d && states[i].equals("追放")) {
						if(results[copl][d] == null) {
							continue;
						}
						content = d + "<span style='font-size: 10px;'>d</span> " + results[copl][d];
					}
				}
			}
			str += "<td style='font-size: 12px; width: 35px;" + bor + color + "'>" + content + "</td>";
		}
		for(int s = 0; s < bodyguardCO.size(); s++) {
			int copl = bodyguardCO.get(s);
			String content = "";
			String bor = "";
			if(s > 0) { bor += " border-left: 0.1px solid #cccccc;"; };
			if(s < bodyguardCO.size() - 1) { bor += " border-right: 0.1px solid #cccccc;"; };
			if(i > 0) { bor += " border-top: 0.1px solid #cccccc;"; };
			if(i < castNum - 1) { bor += " border-bottom: 0.1px solid #cccccc;"; };
			color = " ";
			if(i == copl) {
				color += " background-color: " + roleBackColor[roleStrToId("狩人")] + ";";
				content += "[狩" + (s+1) + "]";
			}
			else {
				color += " background-color: #f5fff6;";
				//*
				for(int d = 1; d <= maxDay; d++) {
					if(targets[copl][d] == i) {
						if(!content.equals("")) {
							content += ", ";
						}
						boolean novic = true;
						boolean deadguardtarget = false;
						for(int t = 0; t < castNum; t++) {
							if(statedays[t] == d && states[t].equals("犠牲")) {
								if(t == i) {
									deadguardtarget = true;
								}
								novic = false;
							}
						}
						String textcolor = novic ? "#009111" : deadguardtarget ? "#ff0000" : "#000000";
						content += "<span style='color: " + textcolor + ";'>" + d + "<span style='font-size: 10px;'>d</span></span>";
					}
				}
				//*/
			}
			str += "<td style='font-size: 12px; padding: 0px 1px 0px 1px; min-width: 35px; white-space: nowrap; " + bor + color + "'>" + content + "</td>";
		}
		str += "<td style='width: 3px; border-top: 0px solid green; border-bottom: 0px solid black;'></td>" + plnames;
		
		str += "</tr>";
	}
	str += "</table>";
	str += "<br><span style='font-size:10.5px;'>　　○:その役職が確定　●:CO　×:その役職でない　△:その役職を乗っ取られている可能性あり</span><br>";
	str += "</span><span class='right-table'>";
	
	str += "</span></span></div>";
	return str;
}
%>

<%-- 役職ラベル getTableLabel(String[][] data), getLabelRole() --%>
<%!
String[] getTableLabel(String[][] data) {
	String[] lab = new String[castNum];
	int id = 0;
	for(int r = 0; r < 10; r++) {
		String color = "";
		if(r < 6) {
			color = " background-color: " + roleBackColor[r] + ";";
		}
		else {
			color = " background-color: " + sideBackColor[r] + "; color: " + roleBackColor[r] + ";";
		}
		for(int c = 0; c < roleNum[r]; c++) {
			lab[id] = "<td style='width:49px; height:17px;" + color + "'>" + rolesStr[r] + "</td>";
			id++;
		}
	}
	return lab;
}

String[] getLabelRole() {
	String[] lab = new String[castNum];
	int id = 0;
	for(int r = 0; r < 10; r++) {
		for(int c = 0; c < roleNum[r]; c++) {
			lab[id] = rolesStr[r];
			id++;
		}
	}
	return lab;
}
%>

<%-- エラー有無 errors() --%>
<%!
String errors() {
	//* 配役
	String errmsg = "";
	if(castNum < 4 || castNum > 21) {
		errmsg += "配役人数が不適切 :[" + castNum + "人]<br>";
	}
	if(roleNum[roleStrToId("人狼")] == 0) {
		errmsg += "人狼がいない<br>";
	}
	if(roleNum[roleStrToId("人狼")] >= castNum - roleNum[roleStrToId("人狼")] - roleNum[roleStrToId("妖狐")]) {
		errmsg += "人狼が人間以上いる :[人狼:" + roleNum[roleStrToId("人狼")] + ", 人間" + (castNum - roleNum[roleStrToId("人狼")] - roleNum[roleStrToId("妖狐")]) + "]<br>";
	}
	if(roleNum[roleStrToId("妖狐")] == 0 && roleNum[roleStrToId("背徳者")] > 0) {
		errmsg += "妖狐がいないのに背徳者がいる<br>";
	}
	List<String> pllist = new ArrayList<>();
	for(String p : players) {
		if(pllist.size() >= castNum) {
			break;
		}
		if(pllist.contains(p)) {
			errmsg += "同じ名前のプレイヤーがいる :[" + p + "]<br>" + players.length;
		}
		pllist.add(p);
	}
	if(selfId != -1) {
		if(!selfRole.equals(" ") && !filter[selfId].equals(" ")) {
			if(!selfRole.equals(filter[selfId])) {
				errmsg += "自役職とフィルタの役職が違う :[自役職:" + selfRole + ", フィルタ:" + filter[selfId] + "]<br>";
			}
		}
	}
	int[] filrole = {0,0,0,0,0,0,0,0,0,0};
	for(int i = 0; i < castNum; i++) {
		if(!filter[i].equals(" ")) {
			filrole[roleStrToId(filter[i])] += 1;
		}
	}
	for(int r = 0; r < 10; r++) {
		if(filrole[r] > roleNum[r]) {
			errmsg += "配役人数より多くフィルタ指定あり :[" + rolesStr[r] + "]<br>";
		}
	}
	int[] pre = {0,0,0,0,0};
	for(int i = 0; i < castNum; i++) {
		if(!COs[i].equals(" ") && !filter[i].equals(" ")) {
			if(roleStrToId(filter[i]) < 6 && !COs[i].equals(filter[i])) {
				errmsg += filter[i] + "が" + COs[i] + "をCOできない :[" + players[i] + "]<br>";
			}
		}
		if(COdays[i] > maxDay) {
			errmsg += "COした日が未来 :[" + players[i] + ", CO日:" + COdays[i] + "]<br>";
		}
		if(1 <= roleStrToId(COs[i]) && roleStrToId(COs[i]) <= 5) {
			pre[roleStrToId(COs[i]) - 1] += 1;
		}
	}
	int pretends = 0;
	//System.out.println(pre[3] + ", " + roleNum[4]);
	if(pre[4] > roleNum[roleStrToId("共有者")]) {
		errmsg += "共有者COが多すぎる(共有者は騙り未対応) :[" + pre[4] + "]<br>";
	}
	for(int c = 0; c < 4; c++) {
		
		pretends += pre[c] == 0 ? 0 : pre[c] - 1;
	}
	if(pretends > roleNum[roleStrToId("妖狐")] + roleNum[roleStrToId("背徳者")] + roleNum[roleStrToId("人狼")] + roleNum[roleStrToId("狂信者")]) {
		errmsg += "騙り数が多すぎる :[" + pretends + "]<br>";
	}
	
	int poip = 0;
	int suip = 0, suid = -1;
	int maxDayvic = 1 + roleNum[roleStrToId("埋毒者")] + roleNum[roleStrToId("妖狐")] + roleNum[roleStrToId("背徳者")];
	int day1vic = 0;
	int[] dead = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
	int[] expe = {-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1};
	for(int i = 0; i < castNum; i++) {
		if(states[i].equals("追放")) {
			if(expe[statedays[i]] != -1) {
				errmsg += "同じ日に追放された人が複数いる :[" + statedays[i] + "]<br>";
			}
			expe[statedays[i]] = i;
		}
		if(states[i].equals("犠牲")) {
			dead[statedays[i]] += 1;
			if(statedays[i] == 1) {
				day1vic++;
			}
		}
		if(states[i].equals("毒殺")) {
			poip += 1;
		}
		if(states[i].equals("後追い")) {
			suip += 1;
			if(suid != -1 && suid != statedays[i]) {
				errmsg += "後追いした日が違う :[" + suid + ", " + statedays[i] + "]<br>";
			}
			suid = statedays[i];
		}
	}
	if(poip > roleNum[roleStrToId("埋毒者")]) {
		errmsg += "毒殺された人が多すぎる :[" + poip + "]<br>";
	}
	if(suip > roleNum[roleStrToId("背徳者")]) {
		errmsg += "後追いした人が多すぎる :[" + suip + "]<br>";
	}
	for(int d = 1; d < maxDay; d++) {
		if(expe[d] == -1) {
			errmsg += "追放された人がいない日がある :[" + d + "]<br>";
		}
	}
	for(int d = 2; d <= maxDay; d++) {
		if(dead[d] > maxDayvic) {
			errmsg += d + "日目の犠牲者が多すぎる :[" + dead[d] + "]<br>";
		}
	}
	if(lack) {
		if(day1vic > 1 && day1vic != roleNum[roleStrToId("妖狐")] + roleNum[roleStrToId("背徳者")] && day1vic != roleNum[roleStrToId("妖狐")] + roleNum[roleStrToId("背徳者")] + 1) {
			errmsg += "初日の犠牲者数が不適切 :[" + day1vic + "]<br>";
		}
	}
	else {
		if(day1vic != roleNum[roleStrToId("妖狐")] + roleNum[roleStrToId("背徳者")] && day1vic != 0) {
			errmsg += "初日の犠牲者数が不適切 :[" + day1vic + "]<br>";
		}
	}
	int vicMax = isNight ? maxDay - 1 : maxDay;
	for(int i = 0; i < castNum; i++) {
		if(COs[i].equals("占い師")) {
			int bc = 0;
			List<Integer> targetlist = new ArrayList<>();
			for(int d = 1;  d <= vicMax && getDeadRank(i) > 2 * d - 1; d++) {
				if(targetlist.contains(targets[i][d]) && targets[i][d] != -1) {
					errmsg += "同じ対象を複数回占えない :[占い師:" + players[i] + ", 対象:" + players[targets[i][d]] + "]<br>";
				}
				targetlist.add(targets[i][d]);
				if(results[i][d] != null) {
					if(results[i][d].equals("●")) {
						bc++;
					}
				}
			}
			if(bc > roleNum[roleStrToId("人狼")]) {
				errmsg += "占い結果での●出し数が多すぎる :[占い師:" + players[i] + "]<br>";
			}
		}
		if(COs[i].equals("霊能者")) {
			int bc = 0;
			for(int d = 1; d <= vicMax - 1 && getDeadRank(i) > 2 * d + 1; d++) {
				if(results[i][d] != null) {
					if(results[i][d].equals("●")) {
						bc++;
					}
				}
			}
			if(bc >= roleNum[roleStrToId("人狼")]) {
				errmsg += "霊能結果での●出し数が多すぎる :[霊能者:" + players[i] + "]<br>";
			}
		}
	}
	
	if(errmsg.equals("")) {
		err = false;
	}
	else {
		err = true;
	}
	return errmsg;
}
%>

<!DOCTYPE html>
<html lang="ja">
<head>
<meta name="viewport" content="width=1127, initial-scale=1">
<meta charset="UTF-8">
<title>配役設定</title>
<style>
  body {
    font-family: sans-serif;
    font-size: 14px;
    min-width: 1127px;
  }
  table {
    border-collapse: collapse;
    display: inline-block;
    vertical-align: middle;
  }
  th, td {
    border: 1px solid #000;
    padding: 0px;
    text-align: center;
  }
  .green { color: #00bb11; }
  .red { color: #ff1111; }
  .blue { color: #2222ff; }
  input[type="number"] {
    width: 40px;
    text-align: right;
  }
  .controls {
    display: inline-block;
    margin-left: 10px;
    vertical-align: top;
  }
  .bottom-options {
    margin-top: 5px;
  }
  #summary {
    margin-bottom: 5px;
  }
  #error {
    color: red;
    font-weight: bold;
    margin-bottom: 5px;
  }
  .container {
      display: flex;
  }
  .left-table {
      margin-right: 20px;
  }
  .right-tables {
    display: flex;
    flex-direction: column;
    gap: 20px;
  }
  .right-table {
    display: flex;
    flex-direction: column;
    gap: 7px;
  }
  	/* Chrome, Safari, Edge */
  select {
	-webkit-appearance: none;
	-moz-appearance: none;
	appearance: none;
	text-align: center;
	box-sizing: border-box;
	line-height: normal;
	vertical-align: middle;
	margin: 0;
  }

	/* Firefox（背景画像の矢印も非表示に） */
	select::-ms-expand {
	  display: none;
	}
	
	input.num-input {
    /* 共通デザイン */
    padding: 3px;
    width: 100px;
    text-align: center; /* 入力値を中央に */
	line-height: normal;
	vertical-align: middle;
    /* スピンボタンを非表示にする */
  	}

  	/* Chrome, Safari, Edge */
  	input.num-input::-webkit-inner-spin-button,
  	input.num-input::-webkit-outer-spin-button {
  	  -webkit-appearance: none;
  	  margin: 0;
  	}

  	/* Firefox */
  	input.num-input {
  	  -moz-appearance: textfield;
  	}
  	
  	.rel {
      font-size: 19px;
      padding: -1px;
    }

	/* not-candidate付きだけ標準チェックを非表示 */
    input[type="checkbox"].not-candidate {
      display: none;
    }

    /* not-candidate 用のカスタム枠（標準チェックに近い大きさ） */
    input[type="checkbox"].not-candidate + label {
      display: inline-block;
      width: 1em;     /* フォントサイズに依存するので環境に合わせやすい */
      height: 19.9px;
      text-align: center;
      line-height: 1em;
      font-size: 1em;
      cursor: pointer;
      user-select: none;
      vertical-align: middle; /* 標準チェックと高さを揃える */
      /* border: 1px solid black; */
      border: 0px solid #000066;
      padding: 0px 0px 0px 0px;
    }

    /* チェックされたとき「×」表示 */
    input[type="checkbox"].not-candidate:checked + label::after {
      content: "×";
      font-size: 0.9em; /* 少し小さめにして枠に収める */
      line-height: 1em;
    }
.tab-bar { display: flex; flex-wrap: wrap; gap: 4px; margin: 10px 0 6px 0; }
.tab-btn { font-size: 13px; padding: 4px 12px; border: 1px solid #000066; background: #f4f4f8; cursor: pointer; }
.tab-btn span { font-size: inherit !important; }
.tab-btn.active { background: #ffffff; border-bottom: 3px solid #000066; font-weight: bold; }
.main-tabs { margin-top: 14px; }
.tab-btn.main { font-size: 15px; padding: 6px 26px; }
.tab-nav { display: flex; align-items: stretch; margin: 10px 0 6px 0; }
.nav-left { display: flex; flex-direction: column; align-items: stretch; gap: 4px; padding-right: 12px; margin-right: 12px; border-right: 2px solid #000066; }
.nav-left .tab-btn { text-align: left; white-space: nowrap; }
.nav-right .view-select { margin: 3px 0; }
body { margin: 6px 10px; }
#error { margin: 0; }
#summary { margin: 2px 0 4px 0; }
.main-tabs { margin: 4px 0; }
.tab-btn.main { font-size: 14px; padding: 3px 22px; }
.controls { margin-left: 8px; }
.controls > div { margin-bottom: 4px; }
.controls > br, .bottom-options > br { display: none; }
.bottom-options { margin: 4px 0 0 0; }
.self-row { margin: 4px 0 6px 0; font-size: 13px; font-weight: bold; }
.view-select { display: flex; flex-wrap: wrap; align-items: center; gap: 4px; margin: 3px 0; }
.view-head { display: inline-block; width: 6.5em; font-size: 14px; white-space: nowrap; }
.view-btn.active { background: #e6e9ff; border-bottom: 3px solid #000066; font-weight: bold; }
.view-btn.off, .view-btn.off:disabled { color: #999999; text-decoration: line-through; cursor: default; background: var(--rl, #f0f0f0); }
.arr-title { display: block; height: 24px; line-height: 24px; font-size: 16px; }
.opt-chk { display: none; }
.opt-btn { display: inline-block; margin: 0 4px 0 0; cursor: pointer; user-select: none; }
.opt-text { display: inline-block; font-size: 13px; padding: 3px 10px; color: #666666;
  border: 1px solid #000066; border-bottom: 3px solid #bbbbcc; background: #f4f4f8; }
.opt-btn:hover .opt-text { background: #eaeaf6; }
.opt-chk:checked + .opt-text { color: #000000; background: #e6e9ff; border-bottom-color: #000066; }
.opt-text.ao::after { content: " なし"; font-size: 11px; }
.opt-chk:checked + .opt-text.ao::after { content: " あり"; }
.opt-group { margin: 0 6px 0 10px; font-size: 13px; }
.view-btn.colored { background: var(--rl); border-color: var(--rc); }
.view-btn.colored:hover { background: var(--rb); }
.view-btn.colored.active { background: var(--rb); border-bottom: 3px solid var(--rc); }
.view-btn.off, .view-btn.off:disabled { border-color: #cccccc; }
.view-btn.hid { border-color: var(--rc); }
.view-btn.hid.active { border-bottom: 3px solid var(--rc); }
.opt-text.ic::after { content: "決着済みを含む"; }
.opt-chk:checked + .opt-text.ic::after { content: "続行中"; }
.opt-text.to::before { content: "乗っ取り"; }
.opt-text.to::after { content: " 考慮する"; font-size: 11px; }
.opt-chk:checked + .opt-text.to::after { content: " 考慮しない"; }
table { max-width: none; }
td, th { white-space: nowrap; }
#pane-input, #pane-result { overflow-x: auto; }
select, input { font-size: 14px; }
</style>
</head>
<body>

<%-- <%= getInput() %> --%>
 
 <%-- <%= Greeter.greet("Taro") %> --%>


 
<p id="error">

<%-- 人数エラー表示 --%>
<% 
//* エラー表示
boolean isSetRole = true;
int humanNum = 0;
castNum = 0;
for(int i = 0; i < rolesNum; i++) {
	if(roleNum[i] == -1) {
		isSetRole = false;
		break;
	}
	castNum += roleNum[i];
	if(i != 6 && i != 8) {
		humanNum += roleNum[i];
	}
}

lackId = lack ? castNum : -1;

if(castNum < minPlayerNum || castNum > maxPlayerNum) {
	isCastError = true;
	out.println("4～21人の範囲で設定してください " + castNum + "人");
}
else {
	isCastError = false;
}
// <button onclick="downloadSampleText()">入力例(ダウンロード)</button>

%>

</p>
<p id="summary">【配役設定】

<%-- 配役表示 --%>
<% 
//* 配役表示
int mw = humanNum - 1;
if(mw == -1) mw = 1;
int plnum = castNum;
if(isSetRole) {
	if(!lack) {
		out.println(castNum + "<span style='font-size: 11px;'>人</span> :");
	}
	else {
		plnum -= 1;
		out.println("(" + (castNum - 1) + "<span style='font-size: 11px;'>人+初日犠牲者</span>) :");
	}
	
}
int nonVillagers = 0;
for(int i = 0; i < rolesNum; i++) {
	String color = "";
	if(i < 6) {
		color = "green";
	}
	else if(i < 8) {
		color = "blue";
		nonVillagers += roleNum[i];
	}
	else {
		color = "red";
		nonVillagers += roleNum[i];
	}
	if(i == roleStrToId("背徳者") && roleNum[roleStrToId("妖狐")] == 0) {
		roleNum[roleStrToId("背徳者")] = 0;
		continue;
	}
	if(i == roleStrToId("人狼") && roleNum[roleStrToId("人狼")] > mw) {
		roleNum[roleStrToId("人狼")] = mw;
	}
	if(roleNum[i] > 0) {
		out.println("<span class=" + color + " style='font-size:14px;'>" + rolesStr[i] + roleNum[i] + "</span>");	
	}
}
int countExpell = (plnum - 1) / 2;
String leave = plnum % 2 == 1 ? "" : "<span style='font-size: 13px;'>.5</span>";
out.println("　[ <span style='font-size: 15px; font-weight: 441;'>" + countExpell + "</span>" + leave + "<span style='font-size: 10.5px;'> 縄 </span><span style='font-size: 15px; font-weight: 441;'>" + nonVillagers + "</span><span style='font-size: 10.5px;'> 人外</span> ]");

%>

</p>
<form action="BoardArrange.jsp" method="post" id="myForm">
<div class="tab-bar main-tabs">
  <button type="button" class="tab-btn main active" id="main-btn-input">入力</button>
  <button type="button" class="tab-btn main" id="main-btn-result">結果</button>
</div>
<div id="pane-input">
<table id="rolesTable">
  <tr>
    <td class="green" style="font-size:14px;">村人</td>
    <td><input type="number" name="rt_0" class="num-input" value="<%=roleNum[roleStrToId("村人")] %>" min="0" style="width:21px; height:14px;"></td>
    <td class="green" style="font-size:14px;">霊能者</td>
    <td><input type="number" name="rt_2" class="num-input" value="<%=roleNum[roleStrToId("霊能者")] %>" min="0" max="1" style="width:21px; height:14px;"></td>
    <td class="green" style="font-size:14px;">埋毒者</td>
    <td><input type="number" name="rt_4" class="num-input" value="<%=roleNum[roleStrToId("埋毒者")] %>" min="0" max="1" style="width:21px; height:14px;"></td>
    <td class="blue" style="font-size:14px;">妖狐</td>
    <td><input type="number" name="rt_6" class="num-input" value="<%=roleNum[roleStrToId("妖狐")] %>" min="0" max="1" style="width:21px; height:14px;"></td>
	<td class="red" style="font-size:14px;">人狼</td>
    <td><input type="number" name="rt_8" class="num-input" value="<% if(roleNum[roleStrToId("人狼")] > mw) { %><%=mw %><% } else { %><%=roleNum[roleStrToId("人狼")] %><% } %>" min="1" style="width:21px; height:14px;"></td>
    
  </tr>
  <tr>
    <td class="green" style="width:63px; font-size:14px;">占い師</td>
    <td><input type="number" name="rt_1" class="num-input" value="<%=roleNum[roleStrToId("占い師")] %>" min="0" max="1" style="width:21px; height:14px;"></td>
    <td class="green" style="width:63px; font-size:14px;">狩人</td>
    <td><input type="number" name="rt_3" class="num-input" value="<%=roleNum[roleStrToId("狩人")] %>" min="0" max="1" style="width:21px; height:14px;"></td>
    <td class="green" style="width:63px; font-size:14px;">共有者</td>
    <td><input type="number" name="rt_5" class="num-input" value="<%=roleNum[roleStrToId("共有者")] %>" min="0" style="width:21px; height:14px;"></td>
    <td class="blue" style="width:63px; font-size:14px;">背徳者</td>
    <td><input type="number" name="rt_7" class="num-input" value="<% if(roleNum[roleStrToId("妖狐")] == 0) { %>0<% } else { %><%=roleNum[roleStrToId("背徳者")] %><% } %>" min="0" style="width:21px; height:14px;"></td>
    <td class="red" style="width:84px; font-size:14px;">狂人/狂信者</td>
    <td><input type="number" name="rt_9" class="num-input" value="<%=roleNum[roleStrToId("狂信者")] %>" min="0" style="width:21px; height:14px;"></td>
    
  </tr>
</table>

<div class="controls">
  <div><input type="text" style="font-size:14px; width:77px; height:21px;" name="searchcast"> <button name="button" value="配役検索">配役検索</button> 
  <button name="button" value="配役設定">配役設定</button>　　　　　　　　<button type="button" onclick="loadSample()">入力例を読み込み</button> </div>
  <br>
  <input type="file" id="fileInput" accept=".txt"><input type="submit" name="button" value="読み込み">
  <input type="hidden" name="fileContent" id="hiddenText">
  　<button onclick="downloadText()">保存(ダウンロード)</button>
  <br>
  <div id="hiddenText2" style="display: none;"><%= downloadInput()  %></div>
  <div id="sampleinput" style="display: none;"><%= downloadSampleInput()  %></div>
</div>

<div class="bottom-options">
  <label class="opt-btn"><input type="checkbox" class="opt-chk" name="sa" <% if(selfAttack){ %>checked<% } %>><span class="opt-text ao">自噛み</span></label>
  <label class="opt-btn"><input type="checkbox" class="opt-chk" name="na" <% if(noAttack){ %>checked<% } %>><span class="opt-text ao">噛み放棄</span></label>
  <label class="opt-btn"><input type="checkbox" class="opt-chk" name="lk" <% if(lack){ %>checked<% } %>><span class="opt-text ao">欠け</span></label>
  <label class="opt-btn"><input type="checkbox" class="opt-chk" name="no" <% if(notOver){ %>checked<% } %>><span class="opt-text to"></span></label>
  <label class="opt-btn"><input type="checkbox" class="opt-chk" name="ic" <% if(isContinue){ %>checked<% } %>><span class="opt-text ic"></span></label>
  <span class="opt-group">潜伏除外役職 :
    <label class="opt-btn"><input type="checkbox" class="opt-chk" name="outHide" value="占い師" <% if(isOutHide("占い師")){ %>checked<% } %>><span class="opt-text">占い師</span></label>
    <label class="opt-btn"><input type="checkbox" class="opt-chk" name="outHide" value="霊能者" <% if(isOutHide("霊能者")){ %>checked<% } %>><span class="opt-text">霊能者</span></label>
    <label class="opt-btn"><input type="checkbox" class="opt-chk" name="outHide" value="狩人" <% if(isOutHide("狩人")){ %>checked<% } %>><span class="opt-text">狩人</span></label>
  </span>
  <button name="button" value="リセット">リセット</button>
</div>

<div class="self-row">
	自分のpl : <%= getPlayerSelect("self", 98, 0, -1, 12) %>　 自役職 : <%= getRoleSelect("selfrole", false, false, 98, 21, 12) %>
	　<%= partnersHtml %>　<input type="submit" name="button" value="整理実行">
</div>

<% if(castNum >= minPlayerNum && castNum <= maxPlayerNum) { %>

<div class="container">
  <!-- 表1：左側 -->
  <div class="left-table">
    <table id="playerTable">
	<tr>
		<td></td>
		<th style="font-size:12px;">pl名<button name="button" value="plリセット" style="width:58px; height:21px; font-size:10.5px;">リセット</button></th>
		<th style="font-size:10px;">フィルタ</th><%= disitionNotFilterLabel() %>
		<th style="font-size:12px;">状態</th>
		<th style="font-size:12px;">CO</th>
		<th style="font-size:10px;">CO日</th>
		<%= getLabelResult() %>
	</tr>
	<% for(int i = 0; i < castNum; i++) { %>
		<tr>
		<% if(i == castNum - 1 && lack) { %>
			<td style="background-color: #dddddd; font-size:10.5px;">欠</td>
			<td><input type="text" name="plName_<%= i %>" value="<%= players[i] %>" style="width:73px; height:15px; font-size:10.5px;"></td>
			<td><%= getRoleSelect("roleFilter_" + i, true, false, 49, 21) %></td><%= disitionNotFilter(i) %>
			<td style="background-color: #aaaaaa; font-size:10.5px;"><input type="number" class="num-input" name="" min="1" value="1" style="width:9px; height:7px; font-size:10.5px;" max="1" onchange="this.form.submit()"> d
			<%= getStateSelect("state_" + i, true, 35) %></td>
			<td style="background-color: #dddddd;">-</td>
			<td style="background-color: #dddddd;">-</td>
			<%= getResult(i) %>
		<% } else { %>
			<td style="font-size:10.5px;"><%= i + 1 %></td>
			<td><input type="text" name="plName_<%= i %>" value="<%= players[i] %>"  style="width:73px; height:15px; font-size:10.5px;"></td>
			<td><%= getRoleSelect("roleFilter_" + i, false, false, 49, 21) %></td><%= disitionNotFilter(i) %>
			
			
			<% 
			String color = " style='font-size:10.5px;'";
			if(request.getParameter("state_" + i) != null) {
				if(!request.getParameter("state_" + i).equals("生存") && !command("リセット")) {
					color = " style='background-color: #aaaaaa; font-size:10.5px;'";
				}
			}
			%>
			<td <%= color %>><input type="number" class="num-input" name="stateday_<%= i %>" min="1" value="<%=statedays[i] %>" style="width:9px; height:7px; font-size:10.5px;" onchange="this.form.submit()"> d
			<%= getStateSelect("state_" + i, false, 35) %></td>
			<% 
			color = "style='padding: 0px 7px;'";
			for(int r = 0; r < rolesStr.length; r++)  {
				if(rolesStr[r].equals(request.getParameter("roleCO_" + i)) && !command("リセット")) {
					if(r > 0) {color = " style='background-color: " + roleBackColor[r] + "; padding: 0px 7px;'";}
				}
			}
			%>
			<td <%= color %>><%= getRoleSelect("roleCO_" + i, false, true, 42) %></td>
			<td><input type="number" class="num-input" name="coday_<%= i %>" min="1" value="<%=COdays[i] %>" style="width:10px; height:7px; font-size:10.5px;" onchange="this.form.submit()"></td>
			<%= getResult(i) %>
		<% } %>
	</tr>
	<% } %>
 </table>

  </div>
  <!-- 表2と表3：右側に縦に並ぶ -->
  <%= maxDay %>日目 <%= getTime() %>　
  <div class="right-tables">
    
  	<button name="button" value="更新">更新</button>
  </div>
</div>

<br>
<div style="height: 14px;">　　
<span style="font-size: 11px; border: 1px solid #000066; padding: 3px 7px 3px 7px;">否定フィルタの表示　
<% 
for(int r = 0; r < 10; r++) {
	if(roleNum[r] > 0) {
		%><input type="checkbox" style="accent-color: #fff; width:11px;" name="printfilter_<%= r %>" onchange="this.form.submit()" <% if(notfilterprint[r]){ %>checked<% } %>>
		<%=rolesStr[r] %> 
		<% 
	}
}
%></span>
</div>
<br>
</div>
<div id="pane-result" style="display:none;">
<%= arrangeTotalHtml %>
</div>

<%-- 変更後 --%>
<% } else { %></div><% } %>

</form>


<%-- ここから説明 --%>


<br>
<br>
<hr><br>
<div style="font-size: 16px;">各役職の詳細</div>
<div><br>
	<table>
	<tr>
	<td style="font-size: 11px; font-weight: 539;">役職名</td>
	<td style="font-size: 11px; font-weight: 539;">陣営</td>
	<td style="font-size: 11px; font-weight: 539;">種族</td>
	<td style="font-size: 11px; font-weight: 539;">占い霊能結果</td>
	<td style="font-size: 11px; font-weight: 539;">最大人数</td>
	<td style="font-size: 11px; font-weight: 539;">詳細</td>
	<td style="font-size: 11px; font-weight: 539;">欠け除外</td>
	<td style="font-size: 11px; font-weight: 539;">別名</td>
	</tr>
	<% for(int i = 0; i < 10; i++) { %>
		<tr><%--  --%>
			<td style="width: 63px; height: 21px; font-size: 13px; font-weight: 441; background-color: <%=roleSemiLightColor[i] %>;"><%=rolesStr[i] %></td>
			<td style="width: 63px; font-size: 11px; font-weight: 539;"><%=sideStr[i] %></td>
			<td style="width: 49px; font-size: 11px; font-weight: 539;"><%=speciesStr[i] %></td>
			<% if(i == roleStrToId("人狼")) { %>
			<td style="width: 91px; font-size: 11px;">● (人狼である)</td>
			<% } else { %>
			<td style="width: 91px; font-size: 11px;">○ (人狼でない)</td>
			<% } %>
			<% if(i == roleStrToId("占い師") || i == roleStrToId("霊能者") || i == roleStrToId("狩人") || i == roleStrToId("埋毒者") || i == roleStrToId("妖狐")) { %>
			<td style="width: 49px; font-size: 11px;">1</td>
			<% } else { %>
			<td style="width: 49px; font-size: 11px;">-</td>
			<% } %>
			<td style="width: 588px; font-size: 11px; text-align: left;">　<%=roleExplainStr[i] %></td>
			<% if(i == roleStrToId("人狼") || i == roleStrToId("埋毒者") || i == roleStrToId("妖狐")) { %>
			<td style="width: 49px; font-size: 11px; font-weight: 735;">○</td>
			<% } else { %>
			<td style="width: 49px; font-size: 11px;">-</td>
			<% } %>
			<td style="width: 119px; font-size: 11px;"><%=anotherName[i] %></td>
		</tr>
	<% } %>
	</table>
</div>

<br><br>

<div class="container">
  <!-- 表1：左側 -->
  <div class="left-table">
  <div>
  <div style="font-size: 16px;">状態の詳細</div>
  <div><br>
      <table>
        <tr>
		<td style="font-size: 11px; font-weight: 539;">状態</td>
		<td style="font-size: 11px; font-weight: 539;">詳細</td>
		</tr>
		<tr>
		<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">生存</td>
		<td style="width: 343px; font-size: 11px; text-align: left;">　追放, 犠牲, 毒殺, 後追いに含まれない生存者.</td>
		</tr>
		<tr>
		<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">犠牲</td>
		<td style="width: 539px; font-size: 11px; text-align: left;">　夜時間の死亡者すべてを指す.　<br>　死亡者には被襲撃, 埋毒者襲撃による反撃毒殺, 妖狐呪殺, 妖狐呪殺による後追いの4つが含まれる.</td>
		</tr>
		<tr>
		<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">追放</td>
		<td style="width: 343px; font-size: 11px; text-align: left;">　昼時間の投票で最多得票になって吊られたプレイヤー.</td>
		</tr>
		<tr>
		<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">毒殺</td>
		<td style="width: 343px; font-size: 11px; text-align: left;">　埋毒者が追放されたことによりランダム毒殺されたプレイヤー.　(埋毒者襲撃は含まない. )</td>
		</tr>
		<tr>
		<td style="width: 91px; height: 21px; font-size: 12px; font-weight: 539;">後追い</td>
		<td style="width: 343px; font-size: 11px; text-align: left;">　妖狐が追放されて後を追って死亡した背徳者のプレイヤー.　(妖狐呪殺での後追いは含まない. )</td>
		</tr>
      </table>
  </div>
  </div><br>
<div style="font-size: 16px;">設定項目</div><br>
<table>
	<tr>
	<td style="font-size: 11px; font-weight: 539;">設定</td>
	<td style="font-size: 11px; font-weight: 539;">詳細</td>
	</tr>
	<tr>
	<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">自噛み</td>
	<td style="width: 343px; font-size: 11px; text-align: left;">　夜に人狼が人狼自身を襲撃することが可能であること.</td>
	</tr>
	<tr>
	<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">噛み放棄</td>
	<td style="width: 343px; font-size: 11px; text-align: left;">　夜に人狼が襲撃しないことが可能であること.</td>
	</tr>
	<tr>
	<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">欠け</td>
	<td style="width: 343px; font-size: 11px; text-align: left;">　配役のうち1役職が初日の生存者に配られない設定.</td>
	</tr>
	<%-- 
	<tr>
	<td style="width: 70px; height: 21px; font-size: 12px; font-weight: 539;">続行中か</td>
	<td style="width: 539px; font-size: 11px; text-align: left;">　ゲームに決着がついてないかどうか.　(オフの場合は決着がついている可能性がある. )</td>
	</tr>
	 --%>
	<tr>
	<td style="width: 91px; height: 21px; font-size: 12px; font-weight: 539;">潜伏除外役職</td>
	<td style="width: 539px; font-size: 11px; text-align: left;">　欠けありのみ有効.　初日にその役職のCOが誰からもなかった場合, その役職は欠けていると判定する. </td>
	</tr>
</table>
  <br><br>
  <div style="font-size: 16px;">否定フィルタについて</div><br>
  <span style="font-size: 13px;">
  プレイヤーの役職候補の意図的に削除をしたい場合、削除対象役職にチェックを入れることで表に1列追加され,　<br>
  削除したい役職のプレイヤーの箇所をクリックすることで ( × と表示) その役職候補を削除した状態で整理を実<br>行します. 
  </span>
</div>

  <!-- 表2と表3：右側に縦に並ぶ -->
  <div class="right-tables">
  <div><div style="font-size: 16px;">各陣営の勝利条件</div><br>
	<table>
	<tr>
	<td style="font-size: 11px; font-weight: 539;">陣営</td>
	<td style="font-size: 11px; font-weight: 539;">詳細</td>
	</tr>
	<tr>
	<td class="green" style="width: 70px; height: 25px; font-size: 13px; font-weight: 539;">村人陣営</td>
	<td style="width: 245px; font-size: 11px; font-weight: 539; text-align: left;">　妖狐死亡 → 人狼全滅</td>
	</tr>
	<tr>
	<td class="blue" style="width: 70px; height: 25px; font-size: 13px; font-weight: 539;">妖狐陣営</td>
	<td style="width: 294px; font-size: 11px; font-weight: 539; text-align: left;">　妖狐生存 かつ (人狼全滅 または 人間数が人狼数以下)</td>
	</tr>
	<tr>
	<td class="red" style="width: 70px; height: 25px; font-size: 13px; font-weight: 539;">人狼陣営</td>
	<td style="width: 245px; font-size: 11px; font-weight: 539; text-align: left;">　妖狐死亡 → 人間数が人狼数以下</td>
	</tr>
	</table>
  </div>
  <div>
  <div style="font-size: 16px;">　詳細</div>
  	<span style="font-size: 13px;">
<ul>
<li><span style="font-weight: 686;">1日目夜 → 1日目昼(1日目議論時間) → 2日目夜...</span> と続きます.</li>
<li>背徳者の後追いは即時です. 翌朝に設定することはできません.</li>
<li>人外COには対応していません. </li>
<li>初日犠牲者(欠け)はCOできません. 共有者欠けの場合フィルタから共有者を選択してください. </li>
<li>占い師欠けでも初日呪殺発生の可能性を含んだ出力がされています. </li>
<li>村騙りや人外の騙りがCOしていて真が潜伏している可能性は考慮していません. </li>
</ul>
  	場合によってはバグによりフィルタが間違っている可能性もあります. <br>
  	あくまで参考程度にし, 出力結果を鵜呑みにしないでください. 
  	</span>
  </div>
  </div>
</div>
<br>
<div class="container">
  <!-- 表1：左側 -->
  <div class="left-table">
  
  </div>
  <div class="right-tables">
  
  </div>
</div>




<br><br>

<script>
    function downloadText() {
      const text = document.getElementById("hiddenText2").textContent;

      const blob = new Blob([text], { type: "text/plain" });
      const link = document.createElement("a");
      link.href = URL.createObjectURL(blob);
      link.download = "werewolf-input.txt";
      link.click();
      URL.revokeObjectURL(link.href);
    }
    
    function downloadSampleText() { //sampleinput
    	const text = document.getElementById("sampleinput").textContent;
        const blob = new Blob([text], { type: "text/plain" });
        const link = document.createElement("a");
        link.href = URL.createObjectURL(blob);
        link.download = "werewolf-sample-input.txt";
        link.click();
        URL.revokeObjectURL(link.href);
    }
    
    function loadSample() {
    	const text = document.getElementById("sampleinput").textContent;
    	document.getElementById("hiddenText").value = text;
    	const form = document.getElementById("myForm");
    	const hidden = document.createElement("input");
    	hidden.type = "hidden";
    	hidden.name = "button";
    	hidden.value = "読み込み";
    	form.appendChild(hidden);
    	form.submit();
    }
    
    document.getElementById("fileInput").addEventListener("change", function(event) {
        const file = event.target.files[0];
        if (!file) return;

        const reader = new FileReader();
        reader.onload = function(e) {
          const text = e.target.result;
          document.getElementById("hiddenText").value = text; 
        };
        reader.readAsText(file, "UTF-8");
      });
    
    function sendWithExtra() {
    	  const form = document.getElementById("myForm");

    	  // 追加で name="extra" を送る
    	  const hidden = document.createElement("input");
    	  hidden.type = "hidden";
    	  hidden.name = "button";
    	  hidden.value = "状態変更";

    	  form.appendChild(hidden);
    	  form.submit();
    }
</script>
<script>
(function() {
	var panels = document.querySelectorAll('.tab-panel');
	if (panels.length === 0) return;
	var items = document.querySelectorAll('.view-item');
	var vbtns = document.querySelectorAll('.view-btn[data-target]');
	var rows = document.querySelectorAll('.view-rows .view-select');

	var nav = document.createElement('div'); nav.className = 'tab-nav';
	var left = document.createElement('div'); left.className = 'nav-left';
	var right = document.createElement('div'); right.className = 'nav-right';
	nav.appendChild(left); nav.appendChild(right);
	for (var r = 0; r < rows.length; r++) { right.appendChild(rows[r]); }
	panels[0].parentNode.insertBefore(nav, panels[0]);

	function label(p) {
		var t = p.querySelector('.tab-title');
		return t ? t.textContent.replace(/\s+/g, ' ').trim() : '';
	}
	var buttons = [];
	var defIndex = 0;
	for (var i = 0; i < panels.length; i++) {
		if (label(panels[i]) === '全体') { defIndex = i; }
	}
	function hideAll() {
		for (var a = 0; a < panels.length; a++) { panels[a].style.display = 'none'; buttons[a].className = 'tab-btn'; }
		for (var b = 0; b < items.length; b++) { items[b].style.display = 'none'; }
		for (var c = 0; c < vbtns.length; c++) { vbtns[c].classList.remove('active'); }
	}
	function showPanel(i) {
		hideAll();
		panels[i].style.display = '';
		buttons[i].className = 'tab-btn active';
		try { sessionStorage.setItem('sel', 'tab:' + label(panels[i])); } catch (e) {}
	}
	function showView(btn) {
		hideAll();
		btn.classList.add('active');
		var t = document.getElementById(btn.getAttribute('data-target'));
		if (t) { t.style.display = ''; }
		try { sessionStorage.setItem('sel', 'view:' + btn.getAttribute('data-key')); } catch (e) {}
	}
	panels.forEach(function(p, i) {
		var b = document.createElement('button');
		b.type = 'button';
		b.className = 'tab-btn';
		b.innerHTML = p.querySelector('.tab-title').innerHTML;
		b.addEventListener('click', function() { showPanel(i); });
		left.appendChild(b);
		buttons.push(b);
	});
	for (var m = 0; m < vbtns.length; m++) {
		vbtns[m].addEventListener('click', function() {
			if (this.classList.contains('active')) { showPanel(defIndex); } else { showView(this); }
		});
	}

	var saved = null;
	try { saved = sessionStorage.getItem('sel'); } catch (e) {}
	var done = false;
	if (saved) {
		if (saved.indexOf('tab:') === 0) {
			for (var s = 0; s < panels.length; s++) {
				if ('tab:' + label(panels[s]) === saved) { showPanel(s); done = true; break; }
			}
		}
		else if (saved.indexOf('view:') === 0) {
			for (var v = 0; v < vbtns.length; v++) {
				if ('view:' + vbtns[v].getAttribute('data-key') === saved) { showView(vbtns[v]); done = true; break; }
			}
		}
	}
	if (!done) { showPanel(defIndex); }
})();
</script>
<script>
(function() {
	var inp = document.getElementById('pane-input');
	var res = document.getElementById('pane-result');
	if (!inp || !res) return;
	var bi = document.getElementById('main-btn-input');
	var br = document.getElementById('main-btn-result');
	if (!bi || !br) return;

	function show(w) {
		inp.style.display = (w === 'input') ? '' : 'none';
		res.style.display = (w === 'result') ? '' : 'none';
		bi.className = 'tab-btn main' + (w === 'input' ? ' active' : '');
		br.className = 'tab-btn main' + (w === 'result' ? ' active' : '');
		try { sessionStorage.setItem('mainTab', w); } catch (e) {}
	}
	bi.addEventListener('click', function() { show('input'); });
	br.addEventListener('click', function() { show('result'); });

	var run = document.querySelectorAll('input[name="button"][value="整理実行"]');
	for (var i = 0; i < run.length; i++) {
		run[i].addEventListener('click', function() {
			try { sessionStorage.setItem('mainTab', 'result'); } catch (e) {}
		});
	}

	var saved = null;
	try { saved = sessionStorage.getItem('mainTab'); } catch (e) {}
	var hasResult = res.querySelector('.tab-panel') !== null;
	show(saved === 'result' && hasResult ? 'result' : 'input');
})();
</script>
<script>
(function() {
	var ms = 13 * 60 * 1000;
	function ping() {
		if (document.hidden) return;
		fetch('ping.jsp', { cache: 'no-store' }).catch(function() {});
	}
	setInterval(ping, ms);
	document.addEventListener('visibilitychange', function() {
		if (!document.hidden) ping();
	});
})();
</script>
<%
saveState(st);
session.setAttribute("board", st);
} // synchronized の終わり
%>
</body>
</html>
