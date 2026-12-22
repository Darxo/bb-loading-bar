// Progress bar in the footer of the loading screen. It is hidden by default and replaces the tip of the day once lb_setProgress is called
var lb_LoadingScreen_createDIV = LoadingScreen.prototype.createDIV;
LoadingScreen.prototype.createDIV = function (_parentDiv)
{
	lb_LoadingScreen_createDIV.call(this, _parentDiv);

	this.mLB_ProgressBar = $('<div class="lb-progressbar display-none"/>');
	this.mContainer.find('.screen-footer:first').append(this.mLB_ProgressBar);
	// Copy of the fill at its previous width. It is added before the fill, so it lies behind it, and only its lost part is visible
	this.mLB_ProgressBarLost = $('<div class="lb-progressbar-fill lb-progressbar-lost display-none"/>');
	this.mLB_ProgressBar.append(this.mLB_ProgressBarLost);
	this.mLB_ProgressBarFill = $('<div class="lb-progressbar-fill"/>');
	this.mLB_ProgressBar.append(this.mLB_ProgressBarFill);
	this.mLB_ProgressBarLabel = $('<div class="lb-progressbar-label text-font-normal font-color-progressbar-label"/>');
	this.mLB_ProgressBar.append(this.mLB_ProgressBarLabel);
	this.mLB_Progress = 0;
};

var lb_LoadingScreen_destroyDIV = LoadingScreen.prototype.destroyDIV;
LoadingScreen.prototype.destroyDIV = function ()
{
	this.mLB_ProgressBar.remove();
	this.mLB_ProgressBar = null;
	this.mLB_ProgressBarLost = null;
	this.mLB_ProgressBarFill = null;
	this.mLB_ProgressBarLabel = null;
	lb_LoadingScreen_destroyDIV.call(this);
};

// Every loading screen starts with the vanilla tip of the day
var lb_LoadingScreen_show = LoadingScreen.prototype.show;
LoadingScreen.prototype.show = function (_data)
{
	lb_LoadingScreen_show.call(this, _data);
	this.mLB_ProgressBar.addClass('display-none');
	this.mLB_ProgressBarLost.addClass('display-none');
	this.mLB_Progress = 0;
	this.mTipOfTheDayLabel.parent().removeClass('display-none');
};

// _data.Progress: 0.0 - 1.0, _data.Text: shown in the middle of the bar
// When the progress goes down, the lost part stays visible until the next update. That is exactly one frozen generation step
LoadingScreen.prototype.lb_setProgress = function (_data)
{
	this.mTipOfTheDayLabel.parent().addClass('display-none');
	this.mLB_ProgressBar.removeClass('display-none');

	if (_data.Progress < this.mLB_Progress)
	{
		this.mLB_ProgressBarLost.css('width', (this.mLB_Progress * 100) + '%').removeClass('display-none');
	}
	else
	{
		this.mLB_ProgressBarLost.addClass('display-none');
	}

	this.mLB_Progress = _data.Progress;
	this.mLB_ProgressBarFill.css('width', (_data.Progress * 100) + '%');
	this.mLB_ProgressBarLabel.html(_data.Text);
};
